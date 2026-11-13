import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';
import 'package:sunbula/features/roles/presentation/no_role_screen.dart';
import 'package:sunbula/features/roles/presentation/role_chooser_screen.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/roles/presentation/role_shell.dart';

import '../../../helpers/golden_harness.dart';
import '../../account/account_fakes.dart';
import '../../student_record/presentation/student_record_fakes.dart';

const _goldens = '../../../goldens';

const _entries = [
  RoleEntry(
    role: AppRole.manager,
    scopeId: 'm1',
    title: 'مسجد النور',
    hint: '٤ حلقات، ٥٢ طالبًا',
  ),
  RoleEntry(
    role: AppRole.teacher,
    scopeId: 'c1',
    title: 'حلقة الفجر',
    hint: 'الجلسة القادمة: غدًا',
  ),
  RoleEntry(
    role: AppRole.guardian,
    scopeId: 'a1',
    title: 'أبنائي',
    hint: 'أحمد',
  ),
];

void main() {
  // Read outside the test's fake clock, where reading the asset never ends.
  late AssetMushafRepository mushaf;
  setUpAll(() async => mushaf = await AssetMushafRepository.load());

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
        goldenApp,
        matchesGoldenFile('$_goldens/role_chooser_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('parent shell on the account tab', (tester) async {
    registerStudentRecordFakes(FakeStudentRecordRepository(), mushaf: mushaf);
    await pumpPhone(
      tester,
      RepaintBoundary(
        child: RoleShell(
          entry: _entries[2],
          account: idleAccountScreen(
            entry: _entries[2],
            name: 'خالد',
            canSwitchRole: true,
          ),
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
      goldenApp,
      matchesGoldenFile('$_goldens/parent_account_tab_1.0.png'),
    );
  }, tags: 'golden');

  testWidgets('no-role screen with sign-out refused', (tester) async {
    await pumpPhone(
      tester,
      RepaintBoundary(
        child: NoRoleScreen(
          name: 'خالد',
          signOutBlocked: true,
          onSignOut: () async {},
        ),
      ),
      textScale: 1,
      height: 690,
      topInset: 28,
    );

    await expectLater(
      goldenApp,
      matchesGoldenFile('$_goldens/no_role_1.0.png'),
    );
  }, tags: 'golden');
}
