import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/sync/outbox_item.dart';

import 'sync_harness.dart';

List<(Object?, Object?, Object?)> recordsOf(OutboxItem item) => [
  for (final r
      in (item.payload['records']! as List).cast<Map<Object?, Object?>>())
    (r['clientRecordId'], r['studentId'], r['status']),
];

void main() {
  late SyncHarness h;

  setUp(() => h = SyncHarness());
  tearDown(() => h.close());

  group('enqueue', () {
    test('queues the payload for the signed-in account, in order', () async {
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-2', key: 'key-2'),
      );

      final items = await h.items();
      expect(
        [for (final i in items) i.payload['idempotencyKey']],
        ['key-1', 'key-2'],
      );
      expect(items.first.accountId, 'acc-1');
      expect(items.first.state, OutboxState.pending);
      expect(items.first.attempts, 0);
      expect(items.first.nextAttemptAt, isNull);
      expect(items.first.createdAt, syncNow);
      expect(items.first.createdAt.isUtc, isTrue);
    });

    test('keeps the order even when the clock goes back', () async {
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      h.now = syncNow.subtract(const Duration(hours: 1));
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-2', key: 'key-2'),
      );

      final items = await h.items();
      expect(
        [for (final i in items) i.payload['idempotencyKey']],
        ['key-1', 'key-2'],
      );
      expect(items.last.createdAt.isAfter(items.first.createdAt), isTrue);
    });

    test('stores recordedAt as a UTC instant', () async {
      await h.outbox.enqueue(OutboxKind.attendance, {
        ...attendance([('r-1', 'student-1', 'PRESENT')]),
        'records': [
          {
            'clientRecordId': 'r-1',
            'studentId': 'student-1',
            'status': 'PRESENT',
            'recordedAt': '2026-11-10T10:00:00+03:00',
          },
        ],
      });
      await h.outbox.enqueue(OutboxKind.recitation, {
        ...recitation('student-1', key: 'key-1'),
        'recordedAt': DateTime.utc(2026, 11, 10, 7, 30),
      });

      final items = await h.items();
      final record = (items.first.payload['records']! as List).single as Map;
      expect(record['recordedAt'], '2026-11-10T07:00:00.000Z');
      expect(items.last.payload['recordedAt'], '2026-11-10T07:30:00.000Z');
    });

    test('needs a signed-in account', () async {
      h.account.set(null);

      await expectLater(
        h.outbox.enqueue(
          OutboxKind.recitation,
          recitation('student-1', key: 'key-1'),
        ),
        throwsStateError,
      );
    });

    for (final (name, payload) in [
      ('attendance without records', {'circleId': circleId, 'date': today}),
      (
        'attendance with a bad status',
        attendance([('r-1', 'student-1', 'SLEEPING')]),
      ),
      (
        'attendance with a bad date',
        attendance([('r-1', 'student-1', 'PRESENT')], date: '10/11/2026'),
      ),
      (
        'attendance with one student twice',
        attendance([
          ('r-1', 'student-1', 'ABSENT'),
          ('r-2', 'student-1', 'PRESENT'),
        ]),
      ),
      (
        'a recitation without its key',
        recitation('student-1', key: 'k')..remove('idempotencyKey'),
      ),
      (
        'a recitation without recordedAt',
        recitation('student-1', key: 'k')..remove('recordedAt'),
      ),
      (
        'attendance with one client record id twice',
        attendance([
          ('r-1', 'student-1', 'ABSENT'),
          ('r-1', 'student-2', 'PRESENT'),
        ]),
      ),
      (
        'a recitation recorded on a date with no time',
        recitation('student-1', key: 'k')..['recordedAt'] = '2026-11-10',
      ),
      (
        'attendance recorded on a date with no time',
        attendance([('r-1', 'student-1', 'PRESENT')])..update(
          'records',
          (_) => [
            {
              'clientRecordId': 'r-1',
              'studentId': 'student-1',
              'status': 'PRESENT',
              'recordedAt': '2026-11-10',
            },
          ],
        ),
      ),
    ]) {
      test('refuses $name', () async {
        final kind = payload.containsKey('circleId')
            ? OutboxKind.attendance
            : OutboxKind.recitation;

        await expectLater(
          h.outbox.enqueue(kind, payload),
          throwsA(isA<ArgumentError>()),
        );
        expect(await h.items(), isEmpty);
      });
    }
  });

  group('ids already queued', () {
    test('refuses a client record id already in the outbox', () async {
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'ABSENT')]),
      );

      await expectLater(
        h.outbox.enqueue(
          OutboxKind.attendance,
          attendance([('r-1', 'student-2', 'PRESENT')], circle: 'circle-2'),
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        [for (final i in await h.items()) recordsOf(i)],
        [
          [('r-1', 'student-1', 'ABSENT')],
        ],
      );
    });

    test('refuses an idempotency key already in the outbox', () async {
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );

      await expectLater(
        h.outbox.enqueue(
          OutboxKind.recitation,
          recitation('student-2', key: 'key-1'),
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        [for (final i in await h.items()) i.payload['studentId']],
        ['student-1'],
      );
    });
  });

  group('one attendance record per student per date', () {
    test('a newer status replaces the student\'s record in the waiting '
        'item, with its own clientRecordId', () async {
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([
          ('r-1', 'student-1', 'ABSENT'),
          ('r-2', 'student-2', 'ABSENT'),
        ]),
      );
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-3', 'student-1', 'PRESENT')]),
      );

      final item = (await h.items()).single;
      expect(recordsOf(item), [
        ('r-2', 'student-2', 'ABSENT'),
        ('r-3', 'student-1', 'PRESENT'),
      ]);
    });

    test('other circles and dates get their own items', () async {
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'ABSENT')]),
      );
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-2', 'student-1', 'PRESENT')], date: '2026-11-09'),
      );
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-3', 'student-9', 'PRESENT')], circle: 'circle-2'),
      );

      expect(await h.items(), hasLength(3));
    });

    test('an item on the wire is left alone: the newer record follows it '
        'in a new item', () async {
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'ABSENT')]),
      );
      final sending = (await h.items()).single;
      await h.outbox.markSending(sending.id);

      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-2', 'student-1', 'PRESENT')]),
      );

      final items = await h.items();
      expect(items, hasLength(2));
      expect(items.first.id, sending.id);
      expect(recordsOf(items.first), [('r-1', 'student-1', 'ABSENT')]);
      expect(recordsOf(items.last), [('r-2', 'student-1', 'PRESENT')]);
    });

    test('an item that comes back from the wire drops the records a newer '
        'item replaced', () async {
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([
          ('r-1', 'student-1', 'ABSENT'),
          ('r-2', 'student-2', 'ABSENT'),
        ]),
      );
      final sending = (await h.items()).single;
      await h.outbox.markSending(sending.id);
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-3', 'student-1', 'PRESENT')]),
      );

      await h.outbox.markRetry(
        sending,
        notBefore: syncNow.add(const Duration(seconds: 5)),
      );

      final items = await h.items();
      expect(recordsOf(items.first), [('r-2', 'student-2', 'ABSENT')]);
      expect(recordsOf(items.last), [('r-3', 'student-1', 'PRESENT')]);
    });

    test('a newer status takes the student out of a refused item', () async {
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([
          ('r-1', 'student-1', 'ABSENT'),
          ('r-2', 'student-2', 'ABSENT'),
        ]),
      );
      final refused = (await h.items()).single;
      await h.outbox.markSending(refused.id);
      await h.outbox.markFailed(refused, 'STUDENT_NOT_IN_CIRCLE');

      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-3', 'student-1', 'PRESENT')]),
      );
      var items = await h.items();
      expect(items.first.state, OutboxState.failed);
      expect(recordsOf(items.first), [('r-2', 'student-2', 'ABSENT')]);
      expect(recordsOf(items.last), [('r-3', 'student-1', 'PRESENT')]);

      // Once nothing is left in it, the refused item goes.
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-4', 'student-2', 'PRESENT')]),
      );
      items = await h.items();
      expect(items.single.state, OutboxState.pending);
      expect(recordsOf(items.single), [
        ('r-3', 'student-1', 'PRESENT'),
        ('r-4', 'student-2', 'PRESENT'),
      ]);
    });
  });

  test('a merge that would pass 200 records starts a new item', () async {
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([
        for (var i = 0; i < 200; i++) ('r-$i', 'student-$i', 'PRESENT'),
      ]),
    );
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([('r-200', 'student-200', 'ABSENT')]),
    );
    // A student already in the full item is replaced, not added.
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([('r-201', 'student-5', 'LATE')]),
    );

    final [full, next] = await h.items();
    expect(full.recordCount, 199);
    expect(recordsOf(full), isNot(contains(('r-5', 'student-5', 'PRESENT'))));
    expect(recordsOf(next), [
      ('r-200', 'student-200', 'ABSENT'),
      ('r-201', 'student-5', 'LATE'),
    ]);
  });

  group('items the app cannot read', () {
    final unreadable = attendance([('r-x', 'student-9', 'PRESENT')])
      ..update(
        'records',
        (_) => [
          {
            'clientRecordId': 'r-x',
            'studentId': 'student-9',
            'status': 'ON_LEAVE',
            'recordedAt': syncNow.toIso8601String(),
          },
        ],
      );

    test('do not stop records of the same sheet from queueing', () async {
      await h.insertRaw(
        id: 'old-item',
        kind: OutboxKind.attendance,
        payload: unreadable,
      );

      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'ABSENT')]),
      );

      final [old, queued] = await h.items();
      expect(old.payload, unreadable);
      expect(recordsOf(queued), [('r-1', 'student-1', 'ABSENT')]);
      expect(await h.outbox.unsentCount(), 2);
    });

    test('are settled as they are', () async {
      await h.insertRaw(
        id: 'old-item',
        kind: OutboxKind.attendance,
        payload: unreadable,
        state: OutboxState.sending,
      );
      final item = (await h.items()).single;

      await h.outbox.markRetry(item, notBefore: syncNow);
      expect((await h.items()).single.attempts, 1);
      await h.outbox.markFailed(item, 'MALFORMED_REQUEST');

      final failed = (await h.items()).single;
      expect(failed.state, OutboxState.failed);
      expect(failed.payload, unreadable);
    });
  });

  test('nothing more of an account is claimed while one of its items is on '
      'the wire', () async {
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-2', key: 'key-2'),
    );
    await h.outbox.markSending((await h.items()).first.id);

    final claim = await h.outbox.claimNext('acc-1', now: syncNow);

    expect(claim.item, isNull);
    expect(claim.notBefore, isNull);
    expect(
      [for (final i in await h.items()) i.state],
      [OutboxState.sending, OutboxState.pending],
    );
  });

  group('failed items', () {
    test('watchFailed lists the signed-in account\'s refused items', () async {
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      final item = (await h.items()).single;
      await h.outbox.markSending(item.id);
      await h.outbox.markFailed(item, 'RECORDED_AT_IN_FUTURE');

      final failed = await h.outbox.watchFailed().first;
      expect(failed.single.id, item.id);
      expect(failed.single.lastErrorCode, 'RECORDED_AT_IN_FUTURE');
      h.account.set('acc-2');
      expect(await h.outbox.watchFailed().first, isEmpty);
    });

    test('retryFailed queues the item again, from the start', () async {
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      var item = (await h.items()).single;
      await h.outbox.markSending(item.id);
      await h.outbox.markRetry(
        item,
        notBefore: syncNow.add(const Duration(seconds: 5)),
      );
      item = (await h.items()).single;
      await h.outbox.markSending(item.id);
      await h.outbox.markFailed(item, 'RECORDED_AT_IN_FUTURE');

      await h.outbox.retryFailed(item.id);

      item = (await h.items()).single;
      expect(item.state, OutboxState.pending);
      expect(item.attempts, 0);
      expect(item.nextAttemptAt, isNull);
      expect(item.payload['idempotencyKey'], 'key-1');
    });

    test('retryFailed leaves other accounts\' items alone', () async {
      await h.outbox.enqueue(
        OutboxKind.recitation,
        recitation('student-1', key: 'key-1'),
      );
      final item = (await h.items()).single;
      await h.outbox.markSending(item.id);
      await h.outbox.markFailed(item, 'RECORDED_AT_IN_FUTURE');
      h.account.set('acc-2');

      await h.outbox.retryFailed(item.id);

      expect((await h.items()).single.state, OutboxState.failed);
    });
  });

  test('unsent counts every record of the signed-in account, refused ones '
      'included', () async {
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([
        ('r-1', 'student-1', 'PRESENT'),
        ('r-2', 'student-2', 'PRESENT'),
      ]),
    );
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    final recitationItem = (await h.items()).last;
    await h.outbox.markSending(recitationItem.id);
    await h.outbox.markFailed(recitationItem, 'RECORDED_AT_IN_FUTURE');

    expect(await h.outbox.unsentCount(), 3);
    final counts = await h.outbox.watchCounts().first;
    expect((counts.pending, counts.failed), (2, 1));
    h.account.set('acc-2');
    expect(await h.outbox.unsentCount(), 0);
  });

  test('items left on the wire go back to the queue', () async {
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1'),
    );
    await h.outbox.markSending((await h.items()).single.id);

    await h.outbox.releaseSending();

    expect((await h.items()).single.state, OutboxState.pending);
  });
}
