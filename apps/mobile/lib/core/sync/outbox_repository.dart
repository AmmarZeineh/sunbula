import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import 'outbox_item.dart';
import 'outbox_payloads.dart';
import 'signed_in_account.dart';

/// Records the server refused one by one inside a delivered attendance
/// request, with the code of each.
typedef RejectedRecord = ({String clientRecordId, String code});

/// What [OutboxRepository.claimNext] found.
final class OutboxClaim {
  const OutboxClaim.none() : item = null, notBefore = null;

  const OutboxClaim.taken(OutboxItem this.item) : notBefore = null;

  const OutboxClaim.waiting(DateTime this.notBefore) : item = null;

  /// The item taken for sending, now on the wire.
  final OutboxItem? item;

  /// When the oldest waiting item is due, if it is not yet.
  final DateTime? notBefore;
}

/// The signed-in account's unsent records, by state.
final class OutboxCounts {
  const OutboxCounts({required this.pending, required this.failed});

  static const OutboxCounts none = OutboxCounts(pending: 0, failed: 0);

  /// Records waiting (or on the wire).
  final int pending;

  /// Records the server refused, kept for a retry.
  final int failed;

  int get unsent => pending + failed;

  @override
  bool operator ==(Object other) =>
      other is OutboxCounts &&
      other.pending == pending &&
      other.failed == failed;

  @override
  int get hashCode => Object.hash(pending, failed);

  @override
  String toString() => 'OutboxCounts(pending: $pending, failed: $failed)';
}

/// The outbound queue: every class write is saved here first and sent by
/// the `SyncEngine`, so nothing recorded is lost to a missing connection, a
/// killed app or an expired session.
///
/// Items belong to the account that queued them ([SignedInAccount] at the
/// time); what this repository reports is the signed-in account's alone.
///
/// Attendance keeps one record per student per circle and date: a newer
/// record for a student replaces the older one in every item not on the
/// wire, so a status toggled offline is sent only as it was last left.
class OutboxRepository {
  OutboxRepository({
    required this._db,
    required this._account,
    DateTime Function()? now,
    String Function()? newId,
  }) : _now = now ?? DateTime.now,
       _newId = newId ?? const Uuid().v4;

  final AppDatabase _db;
  final SignedInAccount _account;
  final DateTime Function() _now;
  final String Function() _newId;
  final StreamController<void> _queued = StreamController<void>.broadcast();

  $OutboxItemsTable get _items => _db.outboxItems;

  /// Queues [payload] (see [OutboxKind] for its shape) for the signed-in
  /// account. Every `recordedAt` is stored as a UTC instant.
  ///
  /// Throws [StateError] when no account is signed in, and [ArgumentError]
  /// when [payload] is not a payload of [kind] or reuses a `clientRecordId`
  /// or `idempotencyKey` already queued.
  Future<void> enqueue(OutboxKind kind, Map<String, Object?> payload) async {
    final accountId = _account.id;
    if (accountId == null) {
      throw StateError('No account is signed in to queue records for');
    }
    final normalized = normalizedPayload(kind, payload);
    await _db.transaction(() async {
      await _refuseQueuedIds(kind, normalized);
      switch (kind) {
        case OutboxKind.attendance:
          await _queueAttendance(
            accountId,
            AttendancePayload.fromJson(normalized),
          );
        case OutboxKind.recitation:
          await _insert(accountId, kind, normalized);
      }
    });
    _queued.add(null);
  }

  /// The signed-in account's unsent records (pending, on the wire or
  /// refused), each time that changes.
  Stream<int> watchUnsentCount() =>
      watchCounts().map((counts) => counts.unsent).distinct();

  /// The signed-in account's unsent records now.
  Future<int> unsentCount() async {
    final accountId = _account.id;
    if (accountId == null) {
      return 0;
    }
    return _countsOf(await _rowsOf(accountId).get()).unsent;
  }

  /// The signed-in account's [OutboxCounts], each time they change.
  Stream<OutboxCounts> watchCounts() => _forSignedInAccount(
    (accountId) => accountId == null
        ? Stream.value(OutboxCounts.none)
        : _rowsOf(accountId).watch().map(_countsOf).distinct(),
  );

  /// The signed-in account's refused items, oldest first, each time they
  /// change.
  Stream<List<OutboxItem>> watchFailed() => _forSignedInAccount(
    (accountId) => accountId == null
        ? Stream.value(const <OutboxItem>[])
        : (_rowsOf(accountId)
                ..where((t) => t.state.equalsValue(OutboxState.failed)))
              .watch()
              .map((rows) => [for (final row in rows) itemOf(row)]),
  );

  /// The signed-in account's unsent items (pending, on the wire or
  /// refused), in queue order, each time they change: what screens lay over
  /// the cache until it is sent.
  Stream<List<OutboxItem>> watchQueued() => _forSignedInAccount(
    (accountId) => accountId == null
        ? Stream.value(const <OutboxItem>[])
        : _rowsOf(
            accountId,
          ).watch().map((rows) => [for (final row in rows) itemOf(row)]),
  );

  /// Queues the refused item [id] of the signed-in account again, as if
  /// new: no attempts, sent as soon as its turn comes.
  Future<void> retryFailed(String id) async {
    final accountId = _account.id;
    if (accountId == null) {
      return;
    }
    final retried =
        await (_db.update(_items)..where(
              (t) =>
                  t.id.equals(id) &
                  t.accountId.equals(accountId) &
                  t.state.equalsValue(OutboxState.failed),
            ))
            .write(
              const OutboxItemsCompanion(
                state: Value(OutboxState.pending),
                attempts: Value(0),
                nextAttemptAt: Value(null),
                lastErrorCode: Value(null),
              ),
            );
    if (retried > 0) {
      _queued.add(null);
    }
  }

  /// Fires after each [enqueue] and [retryFailed]: something new to send.
  Stream<void> get queued => _queued.stream;

  // The steps of sending, for the SyncEngine.

  /// Puts items a crash left on the wire back in the queue. The server
  /// answers their repeat as the same write.
  Future<void> releaseSending() =>
      (_db.update(_items)
            ..where((t) => t.state.equalsValue(OutboxState.sending)))
          .write(const OutboxItemsCompanion(state: Value(OutboxState.pending)));

  /// Takes the oldest waiting item of [accountId] for sending: marks it as
  /// on the wire and returns it as stored then, in one transaction, so a
  /// record merged into it a moment earlier goes with it and one merged a
  /// moment later goes into a new item. When the oldest item is not due at
  /// [now], nothing is taken and [OutboxClaim.notBefore] says when it is.
  ///
  /// Nothing is taken while one of the account's items is on the wire: the
  /// next one must not overtake it. A wait longer than [maxWait] is over at
  /// once: the clock was set back since it was set.
  Future<OutboxClaim> claimNext(
    String accountId, {
    required DateTime now,
    Duration? maxWait,
  }) => _db.transaction(() async {
    final onTheWire =
        await (_db.select(_items)
              ..where(
                (t) =>
                    t.accountId.equals(accountId) &
                    t.state.equalsValue(OutboxState.sending),
              )
              ..limit(1))
            .getSingleOrNull();
    if (onTheWire != null) {
      return const OutboxClaim.none();
    }
    final row =
        await ((_rowsOf(accountId)
                ..where((t) => t.state.equalsValue(OutboxState.pending)))
              ..limit(1))
            .getSingleOrNull();
    if (row == null) {
      return const OutboxClaim.none();
    }
    final notBefore = row.nextAttemptAt;
    if (notBefore != null &&
        notBefore.isAfter(now) &&
        (maxWait == null || !notBefore.isAfter(now.add(maxWait)))) {
      return OutboxClaim.waiting(notBefore);
    }
    await markSending(row.id);
    return OutboxClaim.taken(itemOf(row).copyWith(state: OutboxState.sending));
  });

  /// Marks [id] as on the wire. It is not changed until it comes back.
  Future<void> markSending(String id) =>
      (_db.update(_items)..where((t) => t.id.equals(id))).write(
        const OutboxItemsCompanion(state: Value(OutboxState.sending)),
      );

  /// The server accepted [item]: it leaves the queue.
  Future<void> markSent(OutboxItem item) =>
      (_db.delete(_items)..where((t) => t.id.equals(item.id))).go();

  /// The server accepted [item] (an attendance request) but refused
  /// [rejected] records in it. The others are done. The refused ones stay
  /// as refused items, one per code, unless a newer record replaced them.
  Future<void> markPartlyRejected(
    OutboxItem item,
    List<RejectedRecord> rejected,
  ) => _db.transaction(() async {
    final payload = await _withoutReplaced(item);
    if (payload == null) {
      // It was read to be sent, so this cannot happen; kept whole all the
      // same, refused under the first code.
      await (_db.update(_items)..where((t) => t.id.equals(item.id))).write(
        OutboxItemsCompanion(
          attempts: Value(item.attempts + 1),
          nextAttemptAt: const Value(null),
          lastErrorCode: Value(rejected.first.code),
          state: const Value(OutboxState.failed),
        ),
      );
      return;
    }
    final byCode = <String, Set<String>>{};
    for (final r in rejected) {
      byCode.putIfAbsent(r.code, () => {}).add(r.clientRecordId);
    }
    var reuseId = true;
    for (final MapEntry(key: code, value: ids) in byCode.entries) {
      final kept = payload.only(ids);
      if (kept.records.isEmpty) {
        continue;
      }
      final row = OutboxItemsCompanion(
        payloadJson: Value(jsonEncode(kept.toJson())),
        attempts: Value(item.attempts + 1),
        nextAttemptAt: const Value(null),
        lastErrorCode: Value(code),
        state: const Value(OutboxState.failed),
      );
      if (reuseId) {
        reuseId = false;
        await (_db.update(
          _items,
        )..where((t) => t.id.equals(item.id))).write(row);
      } else {
        await _db
            .into(_items)
            .insert(
              row.copyWith(
                id: Value(_newId()),
                accountId: Value(item.accountId),
                kind: const Value(OutboxKind.attendance),
                createdAt: Value(item.createdAt),
              ),
            );
      }
    }
    if (reuseId) {
      await markSent(item);
    }
  });

  /// The server refused [item] for good with [code]: it is kept aside,
  /// counted as unsent, until [retryFailed].
  Future<void> markFailed(OutboxItem item, String code) => _settle(
    item,
    OutboxItemsCompanion(
      attempts: Value(item.attempts + 1),
      nextAttemptAt: const Value(null),
      lastErrorCode: Value(code),
      state: const Value(OutboxState.failed),
    ),
  );

  /// [item] did not get through: it waits until [notBefore] and then goes
  /// again, first in line.
  Future<void> markRetry(
    OutboxItem item, {
    required DateTime notBefore,
    String? code,
  }) => _settle(
    item,
    OutboxItemsCompanion(
      attempts: Value(item.attempts + 1),
      nextAttemptAt: Value(notBefore.toUtc()),
      lastErrorCode: Value(code),
      state: const Value(OutboxState.pending),
    ),
  );

  /// Something failed while [item] was on the wire (a bug, a database that
  /// failed): it goes back to the queue as it is, first in line, to go again
  /// at [notBefore], with the attempt counted. Its payload is not read, so
  /// even an item the app cannot read goes back. An item no longer on the
  /// wire (already settled) is left alone.
  Future<void> release(OutboxItem item, {required DateTime notBefore}) =>
      (_db.update(_items)..where(
            (t) =>
                t.id.equals(item.id) & t.state.equalsValue(OutboxState.sending),
          ))
          .write(
            OutboxItemsCompanion(
              attempts: Value(item.attempts + 1),
              nextAttemptAt: Value(notBefore.toUtc()),
              state: const Value(OutboxState.pending),
            ),
          );

  /// [item] could not be sent because the session ended: it waits, with
  /// no attempt counted, for the account to sign in again.
  Future<void> markPaused(OutboxItem item) => _settle(
    item,
    const OutboxItemsCompanion(state: Value(OutboxState.pending)),
  );

  /// Lets [accountId]'s waiting items go at once, such as when the
  /// connection comes back.
  Future<void> clearBackoff(String accountId) =>
      (_db.update(_items)..where(
            (t) =>
                t.accountId.equals(accountId) &
                t.state.equalsValue(OutboxState.pending),
          ))
          .write(const OutboxItemsCompanion(nextAttemptAt: Value(null)));

  /// The [OutboxItem] a stored [row] holds.
  static OutboxItem itemOf(OutboxRow row) => OutboxItem(
    id: row.id,
    accountId: row.accountId,
    kind: row.kind,
    payload: (jsonDecode(row.payloadJson) as Map).cast<String, Object?>(),
    createdAt: row.createdAt,
    attempts: row.attempts,
    nextAttemptAt: row.nextAttemptAt,
    lastErrorCode: row.lastErrorCode,
    state: row.state,
  );

  /// Writes [changes] to [item], which is back from the wire. An attendance
  /// item first drops the records a newer item replaced while it was out;
  /// left with none, it leaves the queue. One the app cannot read is
  /// settled as it is.
  Future<void> _settle(
    OutboxItem item,
    OutboxItemsCompanion changes,
  ) => _db.transaction(() async {
    var row = changes;
    if (item.kind == OutboxKind.attendance) {
      if (await _withoutReplaced(item) case final payload?) {
        if (payload.records.isEmpty) {
          await markSent(item);
          return;
        }
        row = row.copyWith(payloadJson: Value(jsonEncode(payload.toJson())));
      }
    }
    await (_db.update(_items)..where((t) => t.id.equals(item.id))).write(row);
  });

  /// [item]'s attendance without the students that a later item of the same
  /// circle and date holds a newer record for, or null when the app cannot
  /// read it.
  Future<AttendancePayload?> _withoutReplaced(OutboxItem item) async {
    final payload = _attendanceOf(item.payload);
    if (payload == null) {
      return null;
    }
    final later = <String>{};
    for (final (other, otherPayload) in await _sameSheet(
      item.accountId,
      payload,
    )) {
      if (other.id != item.id && other.createdAt.isAfter(item.createdAt)) {
        later.addAll(otherPayload.studentIds);
      }
    }
    return payload.without(later);
  }

  Future<void> _queueAttendance(
    String accountId,
    AttendancePayload incoming,
  ) async {
    final sameSheet = await _sameSheet(accountId, incoming);
    // The newest waiting item that goes after anything on the wire takes the
    // new records; an item on the wire is never changed.
    (OutboxItem, AttendancePayload)? target;
    for (final entry in sameSheet) {
      switch (entry.$1.state) {
        case OutboxState.pending:
          target = entry;
        case OutboxState.sending:
          target = null;
        case OutboxState.failed:
          break;
      }
    }
    // One request carries at most attendanceMaxRecords records: new ones
    // that would overfill the target start an item of their own.
    var merged = target?.$2.followedBy(incoming);
    if (merged != null && merged.records.length > attendanceMaxRecords) {
      target = null;
      merged = null;
    }
    for (final (item, payload) in sameSheet) {
      if (item.state == OutboxState.sending || item.id == target?.$1.id) {
        continue;
      }
      final rest = payload.without(incoming.studentIds);
      if (rest.records.length == payload.records.length) {
        continue;
      }
      if (rest.records.isEmpty) {
        await markSent(item);
      } else {
        await _writePayload(item.id, rest);
      }
    }
    if (target != null && merged != null) {
      await _writePayload(target.$1.id, merged);
    } else {
      await _insert(accountId, OutboxKind.attendance, incoming.toJson());
    }
  }

  /// [accountId]'s attendance items for [payload]'s circle and date, in
  /// queue order. Items the app cannot read are left out: nothing is merged
  /// into them or taken from them.
  Future<List<(OutboxItem, AttendancePayload)>> _sameSheet(
    String accountId,
    AttendancePayload payload,
  ) async {
    final rows = await (_rowsOf(
      accountId,
    )..where((t) => t.kind.equalsValue(OutboxKind.attendance))).get();
    final sameSheet = <(OutboxItem, AttendancePayload)>[];
    for (final row in rows) {
      final item = itemOf(row);
      final itemPayload = _attendanceOf(item.payload);
      if (itemPayload != null && itemPayload.sameSheetAs(payload)) {
        sameSheet.add((item, itemPayload));
      }
    }
    return sameSheet;
  }

  /// The attendance an item's [payload] holds, or null when the app cannot
  /// read it (a bug, or an item queued by another version of the app).
  static AttendancePayload? _attendanceOf(Map<String, Object?> payload) {
    try {
      return AttendancePayload.fromJson(payload);
    } on FormatException {
      return null;
    }
  }

  /// Throws [ArgumentError] when [payload] (normalized, of [kind]) reuses a
  /// `clientRecordId` or `idempotencyKey` of any queued item: the server
  /// would answer it as that earlier write.
  Future<void> _refuseQueuedIds(
    OutboxKind kind,
    Map<String, Object?> payload,
  ) async {
    Set<String> idsOf(Map<String, Object?> payload) => switch (kind) {
      OutboxKind.attendance => {
        ...?_attendanceOf(payload)?.records.map((r) => r.clientRecordId),
      },
      OutboxKind.recitation => {
        if (payload['idempotencyKey'] case final String key) key,
      },
    };
    final ids = idsOf(payload);
    final rows = await (_db.select(
      _items,
    )..where((t) => t.kind.equalsValue(kind))).get();
    for (final row in rows) {
      final reused = ids.intersection(idsOf(itemOf(row).payload));
      if (reused.isNotEmpty) {
        throw ArgumentError.value(
          payload,
          'payload',
          'Already queued: ${reused.join(', ')}',
        );
      }
    }
  }

  Future<void> _writePayload(String id, AttendancePayload payload) =>
      (_db.update(_items)..where((t) => t.id.equals(id))).write(
        OutboxItemsCompanion(payloadJson: Value(jsonEncode(payload.toJson()))),
      );

  Future<void> _insert(
    String accountId,
    OutboxKind kind,
    Map<String, Object?> payload,
  ) async {
    await _db
        .into(_items)
        .insert(
          OutboxItemsCompanion.insert(
            id: _newId(),
            accountId: accountId,
            kind: kind,
            payloadJson: jsonEncode(payload),
            createdAt: await _nextCreatedAt(),
            state: OutboxState.pending,
          ),
        );
  }

  /// Now, or just after the newest item when the clock reads earlier (it
  /// was set back): the queue's order never depends on the phone's clock.
  Future<DateTime> _nextCreatedAt() async {
    final now = _now().toUtc();
    final newest = _items.createdAt.max();
    final latest = await (_db.selectOnly(
      _items,
    )..addColumns([newest])).map((row) => row.read(newest)).getSingle();
    if (latest == null) {
      return now;
    }
    final after = DateTime.fromMicrosecondsSinceEpoch(latest + 1, isUtc: true);
    return now.isBefore(after) ? after : now;
  }

  /// [accountId]'s items, in queue order.
  SimpleSelectStatement<$OutboxItemsTable, OutboxRow> _rowsOf(
    String accountId,
  ) => _db.select(_items)
    ..where((t) => t.accountId.equals(accountId))
    ..orderBy([
      (t) => OrderingTerm.asc(t.createdAt),
      (t) => OrderingTerm.asc(t.id),
    ]);

  static OutboxCounts _countsOf(List<OutboxRow> rows) {
    var pending = 0;
    var failed = 0;
    for (final row in rows) {
      final records = itemOf(row).recordCount;
      if (row.state == OutboxState.failed) {
        failed += records;
      } else {
        pending += records;
      }
    }
    return OutboxCounts(pending: pending, failed: failed);
  }

  /// [watch] for the signed-in account, switching to the next account's
  /// stream whenever another one signs in.
  Stream<T> _forSignedInAccount<T>(Stream<T> Function(String? id) watch) {
    late final StreamController<T> controller;
    StreamSubscription<T>? current;
    StreamSubscription<String?>? accounts;
    void follow(String? accountId) {
      current?.cancel();
      current = watch(
        accountId,
      ).listen(controller.add, onError: controller.addError);
    }

    controller = StreamController<T>(
      onListen: () {
        accounts = _account.changes.listen(follow);
        follow(_account.id);
      },
      onPause: () {
        current?.pause();
        accounts?.pause();
      },
      onResume: () {
        current?.resume();
        accounts?.resume();
      },
      onCancel: () async {
        await accounts?.cancel();
        await current?.cancel();
      },
    );
    return controller.stream;
  }
}
