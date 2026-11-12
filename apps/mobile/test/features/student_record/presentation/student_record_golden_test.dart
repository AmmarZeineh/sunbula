import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/auth/domain/profile.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/domain/student_gender.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/parent/presentation/child_screen.dart';
import 'package:sunbula/features/parent/presentation/children_bloc.dart';
import 'package:sunbula/features/parent/presentation/children_screen.dart';
import 'package:sunbula/features/student_record/presentation/student_record_bloc.dart';

import '../../../helpers/golden_harness.dart';
import 'student_record_fakes.dart';
import 'student_record_harness.dart';

const _goldens = '../../../goldens';

const omar = GuardianRole(
  studentId: 'student-1',
  studentName: 'عمر يوسف',
  mosqueName: 'مسجد الإيمان',
);
const sara = GuardianRole(
  studentId: 'sara',
  studentName: 'سارة يوسف',
  mosqueName: 'مسجد الإيمان',
);

void main() {
  late AssetMushafRepository mushaf;
  setUpAll(() async => mushaf = await AssetMushafRepository.load());

  /// Today's recitation of An-Naba with two mistakes on page 582, a note,
  /// and the mockup's earlier ones.
  Future<FakeStudentRecordRepository> mockupRepository() async {
    final page = await mushaf.page(582);
    final repository = FakeStudentRecordRepository();
    final base = omarRecord();
    repository.records['student-1'] = omarRecord(
      recitations: [
        recitationOf(
          note:
              'أحسن عمر اليوم، يحتاج مراجعة الآيات ٦ إلى ١١ قبل التسميع '
              'القادم.',
          mistakes: [
            (word: page.lines[3].words[1].ref, type: MistakeType.forgot),
            (word: page.lines[6].words[0].ref, type: MistakeType.diacritics),
          ],
        ),
        ...base.recitations.skip(1),
      ],
    );
    repository.records['sara'] = omarRecord(
      id: 'sara',
      name: 'سارة يوسف',
      gender: StudentGender.female,
      recitations: [
        recitationOf(id: 'r-sara', at: DateTime.utc(2026, 11, 7, 7)),
      ],
      attendance: [day(10, AttendanceStatus.absent)],
    );
    return repository;
  }

  for (final scale in kTextScales) {
    final tag = scaleTag(scale);

    testWidgets('student record at text scale $scale', (tester) async {
      final h = RecordHarness(mushaf, repository: await mockupRepository());
      await h.pump(tester, textScale: scale);

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/student_record_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('memorization detail at text scale $scale', (tester) async {
      final h = RecordHarness(mushaf, repository: await mockupRepository());
      await h.pump(tester, textScale: scale);
      await tester.tap(find.text('تفاصيل الحفظ'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('٢٨'));
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/student_memorization_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('paper sheet at text scale $scale', (tester) async {
      final h = RecordHarness(mushaf, repository: await mockupRepository());
      await h.pump(tester, textScale: scale);
      await tester.tap(find.text('تفاصيل الحفظ'));
      await tester.pumpAndSettle();
      final add = find.text('إضافة محفوظ من الورقة');
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('paper-juz-27')));
      await tester.tap(find.byKey(const ValueKey('paper-juz-26')));
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/student_paper_sheet_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('recitation detail at text scale $scale', (tester) async {
      final h = RecordHarness(mushaf, repository: await mockupRepository());
      await h.pump(tester, textScale: scale);
      await tester.tap(find.textContaining('النبإ').first);
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/student_recitation_detail_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('children list at text scale $scale', (tester) async {
      final repository = await mockupRepository();
      registerStudentRecordFakes(repository, mushaf: mushaf);
      await pumpPhone(
        tester,
        BlocProvider(
          create: (_) => ChildrenBloc(
            repository: repository,
            children: const [omar, sara],
            mushaf: Future.value(mushaf),
            clock: DamascusClock(now: () => todayAt),
          )..add(const ChildrenStarted()),
          child: Scaffold(body: ChildrenScreen(onOpenChild: (_) {})),
        ),
        textScale: scale,
        height: 690,
        topInset: 28,
        bottomInset: 20,
      );
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/parent_children_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('child page at text scale $scale', (tester) async {
      final repository = await mockupRepository();
      registerStudentRecordFakes(repository, mushaf: mushaf);
      await pumpPhone(
        tester,
        ChildScreen(
          child: omar,
          bloc: StudentRecordBloc(
            repository: repository,
            studentId: 'student-1',
            mushaf: Future.value(mushaf),
            clock: DamascusClock(now: () => todayAt),
          )..add(const StudentRecordStarted()),
        ),
        textScale: scale,
        height: 690,
        topInset: 28,
        bottomInset: 20,
      );
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/parent_child_$tag.png'),
      );
    }, tags: 'golden');
  }
}
