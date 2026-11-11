import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/account/domain/unsent_records.dart';

import '../../../helpers/golden_harness.dart';
import '../account_fakes.dart';

const _goldens = '../../../goldens';

/// The mockup's account: three records on the phone, one of them refused.
UnsentSummary _mockupUnsent() => UnsentSummary(
  count: 3,
  refused: const [
    RefusedRecord(
      id: 'item-1',
      kind: RecordKind.recitation,
      code: 'RECORDED_AT_IN_FUTURE',
      studentName: 'عمر يوسف',
    ),
  ],
);

void main() {
  Future<void> pumpAccount(
    WidgetTester tester, {
    required double textScale,
    UnsentSummary? unsent,
  }) async {
    await pumpPhone(
      tester,
      RepaintBoundary(
        child: Scaffold(
          body: idleAccountScreen(
            entry: teacherEntry,
            name: 'أحمد سعيد',
            mosqueName: 'مسجد النور',
            canSwitchRole: true,
            records: FakeUnsentRecords(unsent ?? UnsentSummary.none),
          ),
        ),
      ),
      textScale: textScale,
      height: 690,
      topInset: 28,
      bottomInset: 20,
    );
    await tester.pumpAndSettle();
  }

  for (final scale in kTextScales) {
    final tag = scaleTag(scale);

    testWidgets('account with unsent records at text scale $scale', (
      tester,
    ) async {
      await pumpAccount(tester, textScale: scale, unsent: _mockupUnsent());

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/account_unsent_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('change password at text scale $scale', (tester) async {
      await pumpAccount(tester, textScale: scale);
      await tester.tap(find.text('تغيير كلمة المرور'));
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/account_change_password_$tag.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('account with nothing waiting', (tester) async {
    await pumpAccount(tester, textScale: 1.0);

    await expectLater(
      goldenApp,
      matchesGoldenFile('$_goldens/account_1.0.png'),
    );
  }, tags: 'golden');

  testWidgets('edit name', (tester) async {
    await pumpAccount(tester, textScale: 1.0);
    await tester.tap(find.text('الاسم'));
    await tester.pumpAndSettle();

    await expectLater(
      goldenApp,
      matchesGoldenFile('$_goldens/account_edit_name_1.0.png'),
    );
  }, tags: 'golden');
}
