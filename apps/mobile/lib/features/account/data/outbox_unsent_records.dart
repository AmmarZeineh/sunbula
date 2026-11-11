import 'dart:async';

import '../../../core/db/offline_cache.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/sync/outbox_item.dart';
import '../../../core/sync/outbox_repository.dart';
import '../../../core/sync/signed_in_account.dart';
import '../domain/unsent_records.dart';

/// [UnsentRecords] over the outbox and the sync engine.
class OutboxUnsentRecords implements UnsentRecords {
  OutboxUnsentRecords({
    required this._outbox,
    required this._cache,
    required this._account,
    required this._sendNow,
  });

  final OutboxRepository _outbox;
  final OfflineCache _cache;
  final SignedInAccount _account;
  final Future<void> Function() _sendNow;

  @override
  Stream<UnsentSummary> watch() {
    late final StreamController<UnsentSummary> controller;
    final subscriptions = <StreamSubscription<Object?>>[];
    OutboxCounts? counts;
    List<OutboxItem>? failed;
    // Summaries are built in order; a newer one is never overtaken.
    var built = Future<void>.value();

    void rebuild() {
      final c = counts;
      final f = failed;
      if (c == null || f == null) {
        return;
      }
      built = built
          .then((_) async {
            final summary = UnsentSummary(
              count: c.unsent,
              refused: [for (final item in f) await _refused(item)],
            );
            if (!controller.isClosed) {
              controller.add(summary);
            }
          })
          .catchError((Object error, StackTrace stack) {
            if (!controller.isClosed) {
              controller.addError(error, stack);
            }
          });
    }

    controller = StreamController<UnsentSummary>(
      onListen: () {
        subscriptions
          ..add(
            _outbox.watchCounts().listen((value) {
              counts = value;
              rebuild();
            }, onError: controller.addError),
          )
          ..add(
            _outbox.watchFailed().listen((value) {
              failed = value;
              rebuild();
            }, onError: controller.addError),
          );
      },
      onCancel: () async {
        for (final s in subscriptions) {
          await s.cancel();
        }
        await built;
        await controller.close();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> sendNow() => _sendNow();

  @override
  Future<void> retry(String id) async {
    await _outbox.retryFailed(id);
    await _sendNow();
  }

  Future<RefusedRecord> _refused(OutboxItem item) async {
    final code = item.lastErrorCode ?? 'UNKNOWN';
    switch (item.kind) {
      case OutboxKind.recitation:
        final accountId = _account.id;
        final studentId = item.payload['studentId'];
        final student = accountId == null || studentId is! String
            ? null
            : await _cache.studentOf(accountId, studentId);
        return RefusedRecord(
          id: item.id,
          kind: RecordKind.recitation,
          code: code,
          studentName: student?.value['fullName'] as String?,
        );
      case OutboxKind.attendance:
        LocalDate? date;
        try {
          date = LocalDate.parse(item.payload['date'] as String? ?? '');
        } on FormatException {
          date = null;
        }
        return RefusedRecord(
          id: item.id,
          kind: RecordKind.attendance,
          code: code,
          date: date,
        );
    }
  }
}
