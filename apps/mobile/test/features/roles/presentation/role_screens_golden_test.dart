import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';
import 'package:sunbula/features/roles/presentation/role_chooser_screen.dart';
import 'package:sunbula/features/roles/presentation/role_shell.dart';

import '../../../helpers/golden_harness.dart';

const _goldens = '../../../goldens';

const _entries = [
  RoleEntry(
    role: AppRole.manager,
    scopeId: 'm1',
    title: 'مسجد النور',
    hint: '',
  ),
  RoleEntry(
    role: AppRole.teacher,
    scopeId: 'c1',
    title: 'حلقة الفجر',
    hint: 'مسجد النور',
  ),
  RoleEntry(
    role: AppRole.guardian,
    scopeId: 'a1',
    title: 'أبنائي',
    hint: 'أحمد',
  ),
];

void main() {
  for (final scale in kTextScales) {
    testWidgets('role chooser at text scale $scale', (tester) async {
      await pumpPhone(
        tester,
        RepaintBoundary(
          child: RoleChooserScreen(
            name: 'خالد',
            entries: _entries,
            onChosen: (_) {},
          ),
        ),
        textScale: scale,
        height: 690,
        topInset: 28,
      );

      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('$_goldens/role_chooser_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('parent shell on the account tab', (tester) async {
    await pumpPhone(
      tester,
      RepaintBoundary(
        child: RoleShell(
          entry: _entries[2],
          name: 'خالد',
          canSwitchRole: true,
          signOutBlocked: true,
          onSwitchRole: () {},
          onSignOut: () {},
        ),
      ),
      textScale: 1,
      height: 690,
      topInset: 28,
      bottomInset: 20,
    );
    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('$_goldens/parent_account_tab_1.0.png'),
    );
  }, tags: 'golden');
}
