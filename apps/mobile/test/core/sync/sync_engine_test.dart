import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/db/offline_cache.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/storage/token_store.dart';
import 'package:sunbula/core/sync/outbox_item.dart';
import 'package:sunbula/core/sync/outbox_repository.dart';
import 'package:sunbula/core/sync/sync_engine.dart';
import 'package:sunbula/core/sync/sync_status.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/reported_errors.dart';
import 'sync_harness.dart';

const String attendancePath =
    'PUT /api/v1/circles/$circleId/sessions/$today/attendance';

String recitationPath(String student) =>
    'POST /api/v1/students/$student/recitations';

/// An outbox whose [markSent] fails once, as a full disk would, after the
/// server took the item.
class OutboxFailingOnce extends OutboxRepository {
  OutboxFailingOnce({
    required super.db,
    required super.account,
    super.now,
    super.newId,
  });

  bool _failed = false;

  @override
  Future<void> markSent(OutboxItem item) async {
    if (!_failed) {
      _failed = true;
      throw StateError('disk full');
    }
    return super.markSent(item);
  }
}

/// A cache that cannot be written.
class BrokenCache extends OfflineCache {
  BrokenCache(super.attachedDatabase);

  @override
  Future<void> saveSheet(
    String accountId,
    String circleId,
    LocalDate date,
    Json sheet, {
    required DateTime fetchedAt,
  }) async => throw StateError('cache broken');

  @override
  Future<void> addRecitation(
    String accountId,
    String studentId,
    Json recitation,
  ) async => throw StateError('cache broken');
}

/// An attendance payload this version of the app cannot read (a status it
/// does not know), as one from another version would be.
Map<String, Object?> unreadableAttendance() => {
  'circleId': circleId,
  'date': today,
  'records': [
    {
      'clientRecordId': 'r-x',
      'studentId': 'student-9',
      'status': 'ON_LEAVE',
      'recordedAt': syncNow.toIso8601String(),
    },
  ],
};

void main() {
  late SyncHarness h;

  setUp(() => h = SyncHarness());
  tearDown(() => h.close());

  test('drains in order', () async {
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([('r-1', 'student-2', 'PRESENT')]),
    );
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-3', key: 'key-3'),
    );

    await h.engine.drain();

    expect(h.sends, [
      recitationPath('student-1'),
      attendancePath,
      recitationPath('student-3'),
    ]);
    expect(await h.items(), isEmpty);
  });

  test('replays item after crash without duplicate', () async {
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    final item = (await h.items()).single;
    // The first attempt reached the server, then the app died before the
    // answer: the item is still marked as on the wire.
    await h.outbox.markSending(item.id);
    await h.server.handle(
      RequestOptions(
        path: '/api/v1/students/student-1/recitations',
        method: 'POST',
        headers: {'Authorization': 'Bearer access-1'},
        data: {...item.payload}..remove('studentId'),
      ),
    );
    expect(h.server.recitations, hasLength(1));

    await h.engine.dispose();
    h.engine = h.newEngine();
    await h.start();
    await eventually(() async => (await h.items()).isEmpty);

    expect(h.sends.last, recitationPath('student-1'));
    expect(h.server.bodies.last['idempotencyKey'], 'key-1');
    expect(h.server.recitations, hasLength(1));
  });

  test('permanent 400 RECORDED_AT_IN_FUTURE moves item to failed, not '
      'deleted', () async {
    h.server.script.add(FakeReply.error(400, 'RECORDED_AT_IN_FUTURE'));
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-2', key: 'key-2'),
    );

    await h.engine.drain();

    final failed = await h.outbox.watchFailed().first;
    expect(failed, hasLength(1));
    expect(failed.single.state, OutboxState.failed);
    expect(failed.single.lastErrorCode, 'RECORDED_AT_IN_FUTURE');
    expect(failed.single.payload['idempotencyKey'], 'key-1');
    // The queue moved on, and the refused one still counts as unsent.
    expect(h.sends, [recitationPath('student-1'), recitationPath('student-2')]);
    expect(await h.outbox.unsentCount(), 1);
  });

  test('network error backs off and retries', () async {
    h.server.script.add(FakeSyncServer.offline);
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );

    await h.engine.drain();
    var item = (await h.items()).single;
    expect(item.state, OutboxState.pending);
    expect(item.attempts, 1);
    expect(item.nextAttemptAt, syncNow.add(const Duration(seconds: 5)));

    // Not yet due: nothing goes.
    h.now = syncNow.add(const Duration(seconds: 4));
    await h.engine.drain();
    expect(h.sends, hasLength(1));

    h.now = syncNow.add(const Duration(seconds: 5));
    await h.engine.drain();
    expect(h.sends, hasLength(2));
    expect(await h.items(), isEmpty);
  });

  test('backoff doubles from 5 s and stops at 15 min', () {
    expect(SyncEngine.backoffAfter(0), const Duration(seconds: 5));
    expect(SyncEngine.backoffAfter(1), const Duration(seconds: 10));
    expect(SyncEngine.backoffAfter(4), const Duration(seconds: 80));
    expect(SyncEngine.backoffAfter(7), const Duration(seconds: 640));
    expect(SyncEngine.backoffAfter(8), const Duration(minutes: 15));
    expect(SyncEngine.backoffAfter(400), const Duration(minutes: 15));
  });

  test('a server error is retried like a network error', () async {
    h.server.script.add(FakeReply.error(503, 'TRY_AGAIN'));
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );

    await h.engine.drain();

    final item = (await h.items()).single;
    expect(item.state, OutboxState.pending);
    expect(item.attempts, 1);
    expect(item.lastErrorCode, 'TRY_AGAIN');
  });

  test('a waiting item holds back the ones after it', () async {
    h.server.script.add(FakeSyncServer.offline);
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([('r-1', 'student-1', 'ABSENT')]),
    );
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-2', key: 'key-2'),
    );

    await h.engine.drain();
    await h.engine.drain();

    expect(h.sends, [attendancePath]);
  });

  test('expired access token refreshes then sends', () async {
    h.server.validAccess = 'access-2';
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([('r-1', 'student-1', 'PRESENT')]),
    );

    await h.engine.drain();

    expect(h.server.calls, [
      attendancePath,
      'POST /api/v1/auth/refresh',
      attendancePath,
    ]);
    expect(
      h.tokens.tokens,
      const AuthTokens(accessToken: 'access-2', refreshToken: 'refresh-2'),
    );
    expect(await h.items(), isEmpty);
  });

  test('items of another account are not sent', () async {
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    h.account.set('acc-2');
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-2', key: 'key-2'),
    );

    await h.engine.drain();

    expect(h.sends, [recitationPath('student-2')]);
    final left = await h.items();
    expect(left.single.accountId, 'acc-1');
    expect(left.single.payload['idempotencyKey'], 'key-1');
    expect(await h.outbox.unsentCount(), 0);
    h.account.set('acc-1');
    expect(await h.outbox.unsentCount(), 1);
  });

  test('unsent count stream updates', () async {
    final counts = <int>[];
    final subscription = h.outbox.watchUnsentCount().listen(counts.add);
    addTearDown(subscription.cancel);
    await eventually(() => counts.isNotEmpty);

    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([
        ('r-1', 'student-1', 'PRESENT'),
        ('r-2', 'student-2', 'ABSENT'),
      ]),
    );
    await eventually(() => counts.last == 2);
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    await eventually(() => counts.last == 3);
    await h.engine.drain();
    await eventually(() => counts.last == 0);

    // Each record counts: two attendance records and one recitation.
    expect(counts.first, 0);
    expect(counts, containsAllInOrder([0, 2, 3, 0]));
  });

  test(
    'toggling a student twice offline sends only the latest status',
    () async {
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'ABSENT')]),
      );
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-2', 'student-2', 'PRESENT')]),
      );
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-3', 'student-1', 'PRESENT')]),
      );

      await h.engine.drain();

      expect(h.sends, [attendancePath]);
      final sent = (h.server.bodies.single['records']! as List)
          .cast<Map<Object?, Object?>>();
      expect(
        [
          for (final r in sent)
            (r['clientRecordId'], r['studentId'], r['status']),
        ],
        [('r-2', 'student-2', 'PRESENT'), ('r-3', 'student-1', 'PRESENT')],
      );
    },
  );

  test('a status toggled again and again while the queue sends ends as it '
      'was last left', () async {
    await h.start();
    // Each toggle lands at another point of the engine's work; after each
    // burst, the server holds the burst's last status.
    var i = 0;
    for (var burst = 0; burst < 12; burst++) {
      late String last;
      for (var toggle = 0; toggle <= burst % 3; toggle++, i++) {
        last = i.isEven ? 'ABSENT' : 'PRESENT';
        await h.outbox.enqueue(
          OutboxKind.attendance,
          attendance([('r-$i', 'student-1', last)]),
        );
        for (var turn = 0; turn < i % 4; turn++) {
          await Future<void>.delayed(Duration.zero);
        }
      }
      await eventually(() async => (await h.items()).isEmpty);
      expect(h.server.statusOf['student-1'], last, reason: 'burst $burst');
    }
  });

  test('rejected attendance records become a failed item', () async {
    h.server.rejectStudents['student-2'] = 'STUDENT_NOT_IN_CIRCLE';
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([
        ('r-1', 'student-1', 'PRESENT'),
        ('r-2', 'student-2', 'ABSENT'),
      ]),
    );

    await h.engine.drain();

    final failed = (await h.items()).single;
    expect(failed.state, OutboxState.failed);
    expect(failed.kind, OutboxKind.attendance);
    expect(failed.lastErrorCode, 'STUDENT_NOT_IN_CIRCLE');
    expect(failed.payload['circleId'], circleId);
    expect(failed.payload['date'], today);
    final kept = (failed.payload['records']! as List)
        .cast<Map<Object?, Object?>>();
    expect(kept.single['clientRecordId'], 'r-2');
    expect(await h.outbox.unsentCount(), 1);

    // A retry sends only the refused record.
    h.server.rejectStudents.clear();
    await h.outbox.retryFailed(failed.id);
    await h.engine.drain();
    final retried = (h.server.bodies.last['records']! as List)
        .cast<Map<Object?, Object?>>();
    expect(retried.single['clientRecordId'], 'r-2');
    expect(await h.items(), isEmpty);
  });

  test('records refused for different reasons are kept apart', () async {
    h.server.rejectStudents
      ..['student-1'] = 'STUDENT_NOT_IN_CIRCLE'
      ..['student-2'] = 'EDIT_WINDOW_CLOSED';
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([
        ('r-1', 'student-1', 'PRESENT'),
        ('r-2', 'student-2', 'ABSENT'),
        ('r-3', 'student-3', 'ABSENT'),
      ]),
    );

    await h.engine.drain();

    final failed = await h.outbox.watchFailed().first;
    expect(
      {
        for (final item in failed)
          item.lastErrorCode: [
            for (final r
                in (item.payload['records']! as List)
                    .cast<Map<Object?, Object?>>())
              r['studentId'],
          ],
      },
      {
        'STUDENT_NOT_IN_CIRCLE': ['student-1'],
        'EDIT_WINDOW_CLOSED': ['student-2'],
      },
    );
  });

  test('session expiry pauses the queue and resumes after the same account '
      'signs in', () async {
    h.server
      ..validAccess = 'access-2'
      ..refuseRefresh = true;
    await h.start();
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    await eventually(() => h.sessionsExpired == 1);
    await h.engine.drain();

    // Not refused for good, and not retried while the session is gone.
    final item = (await h.items()).single;
    expect(item.state, OutboxState.pending);
    expect(item.attempts, 0);
    expect(await h.outbox.watchFailed().first, isEmpty);
    final sentWhileExpired = h.sends.length;
    await h.engine.drain();
    expect(h.sends, hasLength(sentWhileExpired));
    // With no session left, neither the foreground nor "send now" lifts it.
    h.resumed.add(null);
    await h.engine.sendNow();
    expect(h.sends, hasLength(sentWhileExpired));

    // The app returns to sign-in, then another account signs in: still
    // nothing goes.
    h.account.set(null);
    h.tokens.tokens = const AuthTokens(
      accessToken: 'access-2',
      refreshToken: 'refresh-2',
    );
    h.account.set('acc-2');
    await h.engine.drain();
    expect(h.sends, hasLength(sentWhileExpired));

    // The same account signs in again: the queue goes on by itself.
    h.account.set(null);
    h.account.set('acc-1');
    await eventually(() async => (await h.items()).isEmpty);
    expect(h.sends.last, recitationPath('student-1'));
    expect(h.server.recitations.keys, ['key-1']);
  });

  group('triggers', () {
    test('enqueueing sends at once', () async {
      await h.start();

      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );

      await eventually(() async => (await h.items()).isEmpty);
      expect(h.sends, [recitationPath('student-1')]);
    });

    test(
      'the connection coming back sends at once, whatever the backoff',
      () async {
        h.server.script.addAll([
          FakeSyncServer.offline,
          FakeSyncServer.offline,
        ]);
        await h.outbox.enqueue(
          OutboxKind.recitation,
          recitation('student-1', key: 'key-1'),
        );
        await h.engine.drain();
        h.now = h.now.add(const Duration(seconds: 5));
        await h.engine.drain();
        expect((await h.items()).single.attempts, 2);
        await h.start();

        h.connectivity.online = false;
        h.connectivity.online = true;

        await eventually(() async => (await h.items()).isEmpty);
        expect(h.sends, hasLength(3));
      },
    );

    test('the app coming back to the foreground sends', () async {
      h.server.script.add(FakeSyncServer.offline);
      await h.start();
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      await eventually(() => h.sends.length == 1);
      h.now = h.now.add(const Duration(seconds: 5));

      h.resumed.add(null);

      await eventually(() async => (await h.items()).isEmpty);
      expect(h.sends, hasLength(2));
    });

    test('a timer retries while items wait', () async {
      h.engine = h.newEngine(pollInterval: const Duration(milliseconds: 20));
      h.server.script.add(FakeSyncServer.offline);
      await h.start();
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      await eventually(() => h.sends.length == 1);

      h.now = h.now.add(const Duration(minutes: 1));

      await eventually(() async => (await h.items()).isEmpty);
      expect(h.sends, hasLength(2));
    });
  });

  group('status', () {
    test('says online or offline, what waits, what was refused, and when it '
        'sends', () async {
      final statuses = <SyncStatus>[];
      final subscription = h.engine.watchStatus().listen(statuses.add);
      addTearDown(subscription.cancel);
      await eventually(() => statuses.isNotEmpty);
      expect(
        statuses.last,
        const SyncStatus(
          online: true,
          pendingCount: 0,
          failedCount: 0,
          syncing: false,
        ),
      );
      expect(statuses.last.showsOfflinePill, isFalse);

      h.connectivity.online = false;
      await eventually(() => !statuses.last.online);
      expect(statuses.last.showsOfflinePill, isTrue);

      h.server.script.add(FakeReply.error(400, 'RECORDED_AT_IN_FUTURE'));
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([
          ('r-1', 'student-1', 'PRESENT'),
          ('r-2', 'student-2', 'PRESENT'),
        ]),
      );
      await eventually(() => statuses.last.pendingCount == 3);
      h.connectivity.online = true;

      await h.engine.drain();
      await eventually(() => statuses.any((s) => s.syncing));
      await eventually(
        () =>
            statuses.last ==
            const SyncStatus(
              online: true,
              pendingCount: 0,
              failedCount: 1,
              syncing: false,
            ),
      );
      expect(statuses.last.unsentCount, 1);
      expect(statuses.last.showsOfflinePill, isTrue);
    });
  });

  group('cache', () {
    test('an attendance answer refreshes the cached sheet', () async {
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'LATE')]),
      );

      await h.engine.drain();

      final sheet = await h.cache
          .watchSheet('acc-1', circleId, LocalDate.parse(today))
          .first;
      expect(sheet!.fetchedAt, syncNow);
      expect(sheet.value['results'], isNull);
      final students = (sheet.value['students']! as List)
          .cast<Map<Object?, Object?>>();
      expect(students.single['status'], 'LATE');
    });

    test('a sent recitation joins the cached ones, newest first', () async {
      await h.cache.saveRecitations('acc-1', 'student-1', [
        recitationReply(id: 'rec-old', studentId: 'student-1', pages: [9]),
      ], fetchedAt: syncNow.subtract(const Duration(days: 1)));
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );

      await h.engine.drain();

      final cached = await h.cache.watchRecitations('acc-1', 'student-1').first;
      expect([for (final r in cached!.value) r['id']], ['rec-1', 'rec-old']);
      expect(cached.fetchedAt, syncNow.subtract(const Duration(days: 1)));
    });
  });

  group('failures', () {
    test('failure after a delivered send keeps order and does not '
        'reapply', () async {
      final reported = captureReportedErrors();
      await h.close();
      h = SyncHarness(outboxOf: OutboxFailingOnce.new);
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'ABSENT')]),
      );
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-2', key: 'key-2'),
      );

      // The server applies the attendance, then the outbox cannot record it.
      await h.engine.drain();

      expect(reported.single.exception, isA<StateError>());
      expect(reported.single.stack, isNotNull);
      expect(h.sends, [attendancePath]);
      final [first, second] = await h.items();
      expect(first.kind, OutboxKind.attendance);
      expect(first.state, OutboxState.pending);
      expect(first.attempts, 1);
      expect(first.nextAttemptAt, syncNow.add(const Duration(seconds: 5)));
      expect(second.state, OutboxState.pending);

      // The recitation behind it waits for it.
      await h.engine.drain();
      expect(h.sends, [attendancePath]);

      h.now = syncNow.add(const Duration(seconds: 5));
      await h.engine.drain();

      expect(h.sends, [
        attendancePath,
        attendancePath,
        recitationPath('student-2'),
      ]);
      expect(h.server.outcomes, ['applied', 'unchanged']);
      expect(h.server.appliedRecordIds, {'r-1'});
      expect(await h.items(), isEmpty);
    });

    test('unsendable attendance becomes failed without throwing', () async {
      final reported = captureReportedErrors();
      await h.insertRaw(
        id: 'old-item',
        kind: OutboxKind.attendance,
        payload: unreadableAttendance(),
      );
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );

      await h.engine.drain();

      final failed = (await h.outbox.watchFailed().first).single;
      expect(failed.id, 'old-item');
      expect(failed.lastErrorCode, 'MALFORMED_REQUEST');
      expect(failed.payload, unreadableAttendance());
      expect(h.sends, [recitationPath('student-1')]);
      expect(await h.outbox.unsentCount(), 1);
      expect(reported, isEmpty);
    });

    test('a recitation that cannot form a request is kept as failed '
        '(MALFORMED_REQUEST)', () async {
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1')..['from'] = 'Al-Baqara',
      );
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-2', key: 'key-2'),
      );

      await h.engine.drain();

      final failed = (await h.outbox.watchFailed().first).single;
      expect(failed.lastErrorCode, 'MALFORMED_REQUEST');
      expect(failed.payload['idempotencyKey'], 'key-1');
      expect(h.sends, [recitationPath('student-2')]);
    });

    test('a crash replay of attendance is answered unchanged and leaves the '
        'queue', () async {
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'LATE')]),
      );
      final item = (await h.items()).single;
      // The request reached the server, then the app died before the
      // answer: the item is still marked as on the wire.
      await h.outbox.markSending(item.id);
      await h.server.handle(
        RequestOptions(
          path: '/api/v1/circles/$circleId/sessions/$today/attendance',
          method: 'PUT',
          headers: {'Authorization': 'Bearer access-1'},
          data: {'records': item.payload['records']},
        ),
      );

      await h.engine.dispose();
      h.engine = h.newEngine();
      await h.start();
      await eventually(() async => (await h.items()).isEmpty);

      expect(h.server.outcomes, ['applied', 'unchanged']);
      expect(h.server.statusOf, {'student-1': 'LATE'});
      expect(await h.outbox.watchFailed().first, isEmpty);
    });

    for (final (kind, payload) in [
      (OutboxKind.recitation, recitation('student-1', key: 'key-1')),
      (OutboxKind.attendance, attendance([('r-1', 'student-1', 'ABSENT')])),
    ]) {
      test('an answer to ${kind.name} that cannot be read still counts as '
          'delivered', () async {
        final reported = captureReportedErrors();
        h.server.script.add(const FakeReply(200, {'unexpected': true}));
        await h.outbox.enqueue(kind, payload);
        await h.outbox.enqueue(
          OutboxKind.recitation,
          recitation('student-2', key: 'key-2'),
        );

        await h.engine.drain();

        // The server applied it: sending it again would only repeat it.
        expect(h.sends, hasLength(2));
        expect(h.sends.last, recitationPath('student-2'));
        expect(await h.items(), isEmpty);
        expect(reported, hasLength(1));
      });
    }

    test('an attendance answer with an outcome this app does not know '
        'counts as delivered, and the queue goes on', () async {
      final reported = captureReportedErrors();
      h.server.script.add(
        const FakeReply(200, {
          'date': today,
          'scheduled': true,
          'session': null,
          'students': <Object>[],
          'results': [
            {'clientRecordId': 'r-1', 'outcome': 'deferred'},
          ],
        }),
      );
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'ABSENT')]),
      );
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-2', key: 'key-2'),
      );

      await h.engine.drain();

      expect(h.sends, [attendancePath, recitationPath('student-2')]);
      expect(await h.items(), isEmpty);
      expect(reported, hasLength(1));
    });

    test('a cache that cannot be written does not hold an item back', () async {
      final reported = captureReportedErrors();
      await h.close();
      h = SyncHarness(cacheOf: BrokenCache.new);
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'ABSENT')]),
      );
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-2', key: 'key-2'),
      );

      await h.engine.drain();

      expect(h.sends, [attendancePath, recitationPath('student-2')]);
      expect(await h.items(), isEmpty);
      expect(reported, hasLength(2));
    });

    test('a wait past the 15 min cap (the clock went back) is over at '
        'once', () async {
      h.server.script.add(FakeSyncServer.offline);
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      await h.engine.drain();
      expect(
        (await h.items()).single.nextAttemptAt,
        syncNow.add(const Duration(seconds: 5)),
      );

      h.now = syncNow.subtract(const Duration(hours: 3));
      await h.engine.drain();

      expect(h.sends, hasLength(2));
      expect(await h.items(), isEmpty);
    });
  });

  group('a pause the session outlived', () {
    /// A 401 the interceptor does not refresh (not about the access token)
    /// pauses the queue, though the session holds.
    Future<void> pausedWithSessionKept() async {
      h.server.script.add(FakeReply.error(401, 'NOT_THIS_TOKEN'));
      await h.start();
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      await eventually(() => h.sends.length == 1);
      await h.engine.drain();
      expect(h.sends, hasLength(1));
      expect(h.sessionsExpired, 0);
    }

    test('ends with the next successful call made with the session', () async {
      await pausedWithSessionKept();

      await h.api.dio.get<Object?>(
        FakeSyncServer.pingPath,
        options: Options(extra: bearerSecured),
      );

      await eventually(() async => (await h.items()).isEmpty);
      expect(h.sends.last, recitationPath('student-1'));
    });

    test('ends when the app comes back to the foreground', () async {
      await pausedWithSessionKept();

      h.resumed.add(null);

      await eventually(() async => (await h.items()).isEmpty);
      expect(h.sends.last, recitationPath('student-1'));
    });

    test('ends with send now', () async {
      await pausedWithSessionKept();

      await h.engine.sendNow();

      expect(h.sends.last, recitationPath('student-1'));
      expect(await h.items(), isEmpty);
    });
  });

  test('send now sends what waits, whatever the backoff, and leaves refused '
      'items refused', () async {
    h.server.script.addAll([
      FakeReply.error(400, 'RECORDED_AT_IN_FUTURE'),
      FakeSyncServer.offline,
    ]);
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-2', key: 'key-2'),
    );
    await h.engine.drain();
    expect(h.sends, hasLength(2));

    await h.engine.sendNow();

    expect(h.sends, [
      recitationPath('student-1'),
      recitationPath('student-2'),
      recitationPath('student-2'),
    ]);
    final left = (await h.items()).single;
    expect(left.state, OutboxState.failed);
    expect(left.payload['idempotencyKey'], 'key-1');
  });
}
