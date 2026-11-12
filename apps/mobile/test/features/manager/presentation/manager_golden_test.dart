import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/format/arabic_format.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/manager/domain/add_student.dart';
import 'package:sunbula/features/manager/presentation/add_student_screen.dart';
import 'package:sunbula/features/manager/presentation/circle_detail_bloc.dart';
import 'package:sunbula/features/manager/presentation/circle_detail_screen.dart';
import 'package:sunbula/features/manager/presentation/circle_form_screen.dart';
import 'package:sunbula/features/manager/presentation/invite_screen.dart';
import 'package:sunbula/features/manager/presentation/manager_home_bloc.dart';
import 'package:sunbula/features/manager/presentation/manager_home_screen.dart';
import 'package:sunbula/features/manager/presentation/mosque_students_bloc.dart';
import 'package:sunbula/features/manager/presentation/mosque_students_tab.dart';
import 'package:sunbula/features/manager/presentation/needs_attention_screen.dart';
import 'package:sunbula/features/manager/presentation/transfer_code_screen.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';

import '../../../helpers/golden_harness.dart';
import '../../class_session/presentation/class_session_fakes.dart';
import '../manager_fakes.dart';

const _goldens = '../../../goldens';

final DateTime _now = DateTime.utc(2026, 11, 10, 9);

StudentRecitation _recited(int surah, int to, int day, RecitationGrade grade) =>
    StudentRecitation(
      range: AyahRange(AyahRef(surah, 1), AyahRef(surah, to)),
      pages: const [582],
      grade: grade,
      recordedAt: DateTime.utc(2026, day > 20 ? 10 : 11, day, 7),
      unsent: false,
    );

/// The mockup's circle: Omar and Mustafa recited on Tuesday, Zaid on 25
/// October.
ClassSession _mockupClass() => sessionOf([
  student(
    'omar',
    name: 'عمر يوسف',
    last: _recited(78, 40, 10, RecitationGrade.veryGood),
  ),
  student(
    'mustafa',
    name: 'مصطفى علي',
    last: _recited(80, 26, 10, RecitationGrade.repeat),
  ),
  student(
    'zaid',
    name: 'زيد محمد',
    last: _recited(78, 10, 25, RecitationGrade.good),
  ),
]);

void main() {
  setUpAll(initArabicFormatting);

  Future<void> pump(WidgetTester tester, Widget screen, double scale) =>
      pumpPhone(
        tester,
        RepaintBoundary(child: screen),
        textScale: scale,
        height: 690,
        topInset: 28,
        bottomInset: 20,
      );

  for (final scale in kTextScales) {
    final tag = scaleTag(scale);

    testWidgets('manager home at text scale $scale', (tester) async {
      final repository = FakeManagerRepository();
      await pump(
        tester,
        Scaffold(
          body: ManagerHomeScreen(
            mosqueId: mosqueId,
            mosqueName: 'مسجد النور',
            onOpenCircle: (_) async {},
            onAddCircle: () async {},
            onOpenAttention: (_) {},
            bloc: ManagerHomeBloc(repository: repository, mosqueId: mosqueId)
              ..add(const ManagerHomeLoaded()),
          ),
        ),
        scale,
      );

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/manager_home_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('circle detail at text scale $scale', (tester) async {
      final sessions = FakeClassSessionRepository()..emit(_mockupClass());
      await pump(
        tester,
        CircleDetailScreen(
          mosqueId: mosqueId,
          circleId: 'circle-1',
          circleName: 'حلقة الفجر',
          summary: summaryOf('circle-1', 'حلقة الفجر', rate: 0.87),
          onOpenStudent: (_, _) {},
          clock: DamascusClock(now: () => _now),
          bloc: CircleDetailBloc(
            repository: FakeManagerRepository(),
            following: FakeCircleFollowing(),
            sessions: sessions,
            mushaf: Future<MushafRepository>.value(FakeMushaf()),
            mosqueId: mosqueId,
            circleId: 'circle-1',
          )..add(const CircleDetailStarted()),
        ),
        scale,
      );

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/manager_circle_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('add circle at text scale $scale', (tester) async {
      await pump(
        tester,
        CircleFormScreen.add(
          mosqueId: mosqueId,
          mosqueName: 'مسجد الإيمان',
          repository: FakeManagerRepository(),
        ),
        scale,
      );
      await tester.enterText(find.byType(TextField).first, 'حلقة العصر');
      await tester.tap(find.text('سبت'));
      await tester.tap(find.text('اثنين'));
      await tester.tap(find.text('أربعاء'));
      await tester.pumpAndSettle();
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/manager_add_circle_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('add student at text scale $scale', (tester) async {
      await pump(
        tester,
        AddStudentScreen(
          circleId: 'circle-1',
          circleName: 'حلقة الفجر',
          addStudent: AddStudent(FakeManagerRepository(), newKey: () => 'k'),
        ),
        scale,
      );
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'ياسر خالد العلي');
      await tester.tap(find.text('ولد'));
      await tester.enterText(fields.at(1), 'خالد العلي');
      await tester.enterText(fields.at(2), '0933 456 789');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/manager_add_student_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('invite at text scale $scale', (tester) async {
      await pump(
        tester,
        InviteScreen(
          title: 'أُضيف ياسر',
          audience: InviteAudience.guardians,
          invites: [
            InviteFor(
              name: 'خالد العلي',
              phone: '+963933456789',
              invite: inviteOf('H4TQ8M2W'),
            ),
          ],
          now: () => _now,
          links: FakeExternalLinks(),
        ),
        scale,
      );

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/manager_invite_$tag.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('needs follow-up', (tester) async {
    await pump(
      tester,
      NeedsAttentionScreen(
        attention: FakeManagerRepository().attentionAnswer,
        onOpenStudent: (_, _) {},
      ),
      1.0,
    );

    await expectLater(
      goldenApp,
      matchesGoldenFile('$_goldens/manager_attention_1.0.png'),
    );
  }, tags: 'golden');

  testWidgets('mosque students', (tester) async {
    final repository = FakeManagerRepository();
    await pump(
      tester,
      Scaffold(
        body: MosqueStudentsTab(
          mosqueId: mosqueId,
          mosqueName: 'مسجد النور',
          onOpenStudent: (_, _) {},
          bloc: MosqueStudentsBloc(repository: repository, mosqueId: mosqueId)
            ..add(const MosqueStudentsLoaded()),
        ),
      ),
      1.0,
    );

    await expectLater(
      goldenApp,
      matchesGoldenFile('$_goldens/manager_students_1.0.png'),
    );
  }, tags: 'golden');

  testWidgets('transfer code', (tester) async {
    await pump(
      tester,
      TransferCodeScreen(
        student: studentOf('s-omar', 'عمر يوسف'),
        repository: FakeManagerRepository(),
      ),
      1.0,
    );

    await expectLater(
      goldenApp,
      matchesGoldenFile('$_goldens/manager_transfer_1.0.png'),
    );
  }, tags: 'golden');
}
