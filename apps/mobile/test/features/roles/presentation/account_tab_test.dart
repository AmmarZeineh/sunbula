import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';
import 'package:sunbula/features/roles/presentation/account_tab.dart';

import '../../../helpers/golden_harness.dart';

const _entry = RoleEntry(
  role: AppRole.teacher,
  scopeId: 'c1',
  title: 'حلقة الفجر',
  hint: 'مسجد النور',
);

void main() {
  Future<List<String>> pumpTab(
    WidgetTester tester, {
    required bool canSwitchRole,
    bool signOutBlocked = false,
  }) async {
    final taps = <String>[];
    await pumpPhone(
      tester,
      Scaffold(
        body: AccountTab(
          name: 'أحمد سعيد',
          entry: _entry,
          canSwitchRole: canSwitchRole,
          signOutBlocked: signOutBlocked,
          onSwitchRole: () => taps.add('switch'),
          onSignOut: () => taps.add('signOut'),
        ),
      ),
      textScale: 1.3,
      height: 690,
    );
    return taps;
  }

  testWidgets('with more than one role, offers switching and names the '
      'current one', (tester) async {
    final taps = await pumpTab(tester, canSwitchRole: true);

    expect(find.text('أستاذ، حلقة الفجر'), findsOneWidget);
    await tester.tap(find.text('تبديل الدور'));
    await tester.tap(find.text('تسجيل الخروج'));
    expect(taps, ['switch', 'signOut']);
  });

  testWidgets('with one role, only signing out', (tester) async {
    await pumpTab(tester, canSwitchRole: false);

    expect(find.text('تبديل الدور'), findsNothing);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
  });

  testWidgets('a refused sign-out says the records must be sent first', (
    tester,
  ) async {
    await pumpTab(tester, canSwitchRole: false);
    expect(find.text('بعد إرسال السجلات'), findsNothing);

    await pumpTab(tester, canSwitchRole: false, signOutBlocked: true);

    expect(find.text('بعد إرسال السجلات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
