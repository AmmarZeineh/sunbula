import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/db/offline_cache.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/sync/outbox_item.dart';
import 'package:sunbula/features/account/data/outbox_unsent_records.dart';
import 'package:sunbula/features/account/domain/unsent_records.dart';

import '../../../core/sync/sync_harness.dart';

void main() {
  late SyncHarness h;
  late OutboxUnsentRecords records;
  late int sent;

  setUp(() {
    h = SyncHarness();
    sent = 0;
    records = OutboxUnsentRecords(
      outbox: h.outbox,
      cache: h.cache,
      account: h.account,
      sendNow: () async => sent++,
    );
  });
  tearDown(() => h.close());

  Future<void> refuse(String code) async {
    final item = (await h.items()).last;
    await h.outbox.markSending(item.id);
    await h.outbox.markFailed(item, code);
  }

  test('counts every record and names the refused ones', () async {
    await h.cache.saveCircle(
      'acc-1',
      CircleSnapshot(
        circleId: circleId,
        date: LocalDate.parse(today),
        students: const [
          {'id': 'student-1', 'fullName': 'عمر يوسف'},
        ],
        progress: const {},
        recitations: const {},
        sheet: null,
      ),
      fetchedAt: syncNow,
    );
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([
        ('r-1', 'student-1', 'PRESENT'),
        ('r-2', 'student-2', 'ABSENT'),
      ]),
    );
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'k-1'),
    );
    await refuse('RECORDED_AT_IN_FUTURE');

    final summary = await records.watch().firstWhere(
      (s) => s.refused.isNotEmpty,
    );

    expect(summary.count, 3);
    final refused = summary.refused.single;
    expect(refused.kind, RecordKind.recitation);
    expect(refused.code, 'RECORDED_AT_IN_FUTURE');
    expect(refused.studentName, 'عمر يوسف');
  });

  test('a retry queues the record again and sends', () async {
    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'k-1'),
    );
    await refuse('RECORDED_AT_IN_FUTURE');
    final id = (await h.items()).single.id;

    await records.retry(id);

    expect((await h.items()).single.state, OutboxState.pending);
    expect(sent, 1);
    final summary = await records.watch().first;
    expect(summary.refused, isEmpty);
    expect(summary.count, 1);
  });

  test('nothing waiting is an empty summary', () async {
    expect((await records.watch().first).isEmpty, isTrue);
  });
}
