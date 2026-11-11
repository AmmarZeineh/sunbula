import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/widgets/mihrab_tab_bar.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';
import 'package:sunbula/features/student_record/presentation/student_record_bloc.dart';
import 'package:sunbula/features/student_record/presentation/student_record_screen.dart';

import '../../../helpers/golden_harness.dart';
import 'student_record_fakes.dart';

/// A student's record on a 320 x 690 phone, over a fake repository whose
/// mushaf is the real one. The service locator holds the fakes the screens
/// reached from it look up.
class RecordHarness {
  RecordHarness(this.mushaf, {FakeStudentRecordRepository? repository})
    : repository = repository ?? FakeStudentRecordRepository() {
    registerStudentRecordFakes(this.repository, mushaf: mushaf);
  }

  final MushafRepository mushaf;
  final FakeStudentRecordRepository repository;
  late StudentRecordBloc bloc;

  StudentRecordBloc newBloc([String studentId = 'student-1']) =>
      StudentRecordBloc(
        repository: repository,
        studentId: studentId,
        mushaf: Future.value(mushaf),
        clock: DamascusClock(now: () => todayAt),
      );

  /// Pumps the record screen, a page above a "home" route so back works.
  /// With [settle] false the load is left running (for the shimmer).
  Future<void> pump(
    WidgetTester tester, {
    double textScale = 1.0,
    String? circleName = 'حلقة الفجر',
    bool settle = true,
    bool withBar = false,
  }) async {
    bloc = newBloc()..add(const StudentRecordStarted());
    // Not closed: the bloc lives in the test's fake-async zone, which only a
    // pump runs, and the test ends with it.
    await pumpPhone(
      tester,
      const Scaffold(body: Center(child: Text(homeText))),
      textScale: textScale,
      height: 690,
      topInset: 28,
      bottomInset: 20,
    );
    Navigator.of(tester.element(find.text(homeText))).push<void>(
      MaterialPageRoute(
        builder: (_) => StudentRecordScreen(
          studentId: 'student-1',
          studentName: 'عمر يوسف',
          circleName: circleName,
          bloc: bloc,
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
    }
  }
}

/// The screen under the one a test opens.
const String homeText = 'الرئيسية';

/// A tab bar like the shell's, for screens that sit above one.
Widget tabBar() => MihrabTabBar(
  tabs: const [
    MihrabTab(icon: Icons.circle, label: 'الطلاب'),
    MihrabTab(icon: Icons.circle, label: 'الحلقة'),
    MihrabTab(icon: Icons.circle, label: 'حسابي'),
  ],
  centerIndex: 1,
  currentIndex: 0,
  onTap: (_) {},
);
