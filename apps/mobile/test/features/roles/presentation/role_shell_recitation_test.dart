import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/di.dart';
import 'package:sunbula/features/class_session/presentation/next_student_card.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/fallback_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/mushaf_page_renderer.dart';
import 'package:sunbula/features/recitation/domain/recitation_repository.dart';
import 'package:sunbula/features/recitation/presentation/recitation_screen.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';
import 'package:sunbula/features/roles/presentation/role_shell.dart';

import '../../../helpers/golden_harness.dart';
import '../../account/account_fakes.dart';
import '../../class_session/presentation/class_session_fakes.dart';
import '../../recitation/presentation/recitation_fakes.dart';

const _entry = RoleEntry(
  role: AppRole.teacher,
  scopeId: 'circle-1',
  title: 'حلقة الفجر',
  hint: '',
);

void main() {
  late AssetMushafRepository mushaf;
  setUpAll(() async => mushaf = await AssetMushafRepository.load());

  testWidgets(
    '"ابدأ التسميع" opens the next student\'s recitation full screen',
    (tester) async {
      registerClassSessionFakes(
        session: mixedSession(recited: true),
        mushaf: mushaf,
      );
      sl
        ..registerSingleton<RecitationRepository>(FakeRecitationRepository())
        ..registerSingleton<MushafPageRenderer>(const FallbackRenderer());

      await pumpPhone(
        tester,
        RoleShell(
          entry: _entry,
          account: idleAccountScreen(entry: _entry, name: 'المعلم'),
        ),
        textScale: 1,
        height: 690,
        topInset: 28,
        bottomInset: 20,
      );
      expect(find.byType(RecitationScreen), findsNothing);

      // The recitation step: a and b recited, so c is next.
      await tester.tap(find.text('ابدأ التسميع'));
      await tester.pumpAndSettle();

      expect(find.byType(RecitationScreen), findsOneWidget);
      expect(find.text('من أين يبدأ؟'), findsOneWidget);
      expect(find.text('مصطفى علي'), findsWidgets);

      // Dismissing the picker closes the recitation, back to the class.
      await tester.tapAt(const Offset(160, 20));
      await tester.pumpAndSettle();
      expect(find.byType(RecitationScreen), findsNothing);
      expect(find.text('ابدأ التسميع'), findsOneWidget);
    },
  );

  testWidgets('a double tap on start opens one recitation', (tester) async {
    registerClassSessionFakes(
      session: mixedSession(recited: true),
      mushaf: mushaf,
    );
    sl
      ..registerSingleton<RecitationRepository>(FakeRecitationRepository())
      ..registerSingleton<MushafPageRenderer>(const FallbackRenderer());
    await pumpPhone(
      tester,
      RoleShell(
        entry: _entry,
        account: idleAccountScreen(entry: _entry, name: 'المعلم'),
      ),
      textScale: 1,
      height: 690,
      topInset: 28,
      bottomInset: 20,
    );

    // The second tap's handler runs with no frame in between, as when it is
    // already on its way.
    final next = tester.widget<NextStudentCard>(find.byType(NextStudentCard));
    next.onStart!();
    next.onStart!();
    await tester.pumpAndSettle();
    expect(find.byType(RecitationScreen), findsOneWidget);

    // One route was pushed: dismissing the picker is back on the class.
    await tester.tapAt(const Offset(160, 20));
    await tester.pumpAndSettle();
    expect(find.byType(RecitationScreen), findsNothing);
    expect(find.text('ابدأ التسميع'), findsOneWidget);
  });

  testWidgets('switching tabs keeps the class as it was', (tester) async {
    registerClassSessionFakes(
      session: mixedSession(recited: true),
      mushaf: mushaf,
    );
    await pumpPhone(
      tester,
      RoleShell(
        entry: _entry,
        account: idleAccountScreen(entry: _entry, name: 'المعلم'),
      ),
      textScale: 1,
      height: 690,
      topInset: 28,
      bottomInset: 20,
    );
    // Opened on the recitation step; the teacher goes to attendance.
    await tester.tap(find.text('الحضور'));
    await tester.pumpAndSettle();
    expect(find.text('لم يُحدَّد'), findsOneWidget);

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    expect(find.text('لم يُحدَّد'), findsNothing);
    await tester.tap(find.text('الحلقة'));
    await tester.pumpAndSettle();

    // Still the attendance step: the tab was kept, not built again.
    expect(find.text('لم يُحدَّد'), findsOneWidget);
    expect(find.byType(NextStudentCard), findsNothing);
  });
}
