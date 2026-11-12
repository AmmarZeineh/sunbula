import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/feedback/failure_view.dart';
import 'package:sunbula/core/design/feedback/shimmer.dart';
import 'package:sunbula/core/design/feedback/stale_data_banner.dart';
import 'package:sunbula/core/design/feedback/sunbula_snackbar.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/student_record/domain/student_record.dart';
import 'package:sunbula/features/student_record/domain/student_record_repository.dart';
import 'package:sunbula/features/student_record/presentation/all_recitations_screen.dart';
import 'package:sunbula/features/student_record/presentation/memorization_screen.dart';
import 'package:sunbula/features/student_record/presentation/recitation_detail_screen.dart';
import 'package:sunbula/features/student_record/presentation/widgets/hatch.dart';
import 'package:sunbula/features/student_record/presentation/widgets/progress_card.dart';

import 'student_record_fakes.dart';
import 'student_record_harness.dart';

void main() {
  late AssetMushafRepository mushaf;
  setUpAll(() async => mushaf = await loadMushaf());

  /// Omar's record with three mistakes on today's recitation.
  Future<CurrentStudentRecord> withMistakes() async {
    final page = await mushaf.page(582);
    return omarRecord(
      recitations: [
        recitationOf(
          note: 'أحسن عمر اليوم',
          mistakes: [
            (word: page.lines[3].words[1].ref, type: MistakeType.forgot),
            (word: page.lines[6].words[0].ref, type: MistakeType.diacritics),
            (word: page.lines[7].words[0].ref, type: MistakeType.forgot),
          ],
        ),
        recitationOf(
          id: 'r-2',
          range: AyahRange(const AyahRef(58, 1), const AyahRef(58, 6)),
          pages: const [543],
          grade: RecitationGrade.repeat,
          at: DateTime.utc(2026, 11, 7, 7),
        ),
      ],
    );
  }

  for (final scale in [1.0, 1.3]) {
    group('at text scale $scale', () {
      testWidgets('the record shows progress, the latest recitations and '
          'attendance', (tester) async {
        final h = RecordHarness(mushaf);
        h.repository.records['student-1'] = await withMistakes();
        await h.pump(tester, textScale: scale);

        expect(find.text('عمر يوسف'), findsOneWidget);
        expect(find.text('حلقة الفجر، منذ سبتمبر'), findsOneWidget);
        expect(find.textContaining('٥١'), findsWidgets);
        expect(find.textContaining('صفحة من ٦٠٤'), findsOneWidget);
        expect(find.text('تفاصيل الحفظ'), findsOneWidget);
        expect(find.text('جزءان كاملان وبعض الجزء ٢٨'), findsOneWidget);
        expect(find.text('٥٠ سورة'), findsOneWidget);
        expect(find.text('سمّعها في التطبيق'), findsOneWidget);
        expect(find.text('آخر التسميعات'), findsOneWidget);
        expect(
          find.text('${mushaf.surah(78).nameAr} ١ إلى ٤٠'),
          findsOneWidget,
        );
        expect(
          find.text('الثلاثاء ١٠ نوفمبر، صفحتان، ٣ أخطاء'),
          findsOneWidget,
        );
        expect(find.text('جيد جدًا'), findsOneWidget);
        expect(find.text('يُعاد'), findsOneWidget);
        expect(find.text('الحضور هذا الشهر'), findsOneWidget);
        expect(find.text('٧ من ٨'), findsOneWidget);
        expect(find.byType(StaleDataBanner), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('history view hides progress and guardians', (tester) async {
        final h = RecordHarness(mushaf);
        h.repository.records['student-1'] = const HistoryStudentRecord(
          studentId: 'student-1',
          fullName: 'عمر يوسف',
          active: true,
        );
        await h.pump(tester, textScale: scale);

        expect(find.text('عمر يوسف'), findsOneWidget);
        expect(find.text('ما زال مسجّلًا في سنبلة'), findsOneWidget);
        expect(find.byType(ProgressCard), findsNothing);
        expect(find.text('آخر التسميعات'), findsNothing);
        expect(find.text('الحضور هذا الشهر'), findsNothing);
        expect(find.text('يوسف'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('a student no longer enrolled says so', (tester) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = const HistoryStudentRecord(
      studentId: 'student-1',
      fullName: 'عمر يوسف',
      active: false,
    );
    await h.pump(tester);

    expect(find.text('غير مسجّل حاليًا'), findsOneWidget);
  });

  testWidgets('a juz added from the paper sheet shows once saved', (
    tester,
  ) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord();
    h.repository.afterPaperChange = () =>
        h.repository.records['student-1'] = omarRecord(
          paper: const [
            PaperPortion(PaperKind.juz, 30, entryId: 'p-1'),
            PaperPortion(PaperKind.juz, 27, entryId: 'p-2'),
          ],
        );
    await h.pump(tester);
    await tester.tap(find.text('تفاصيل الحفظ'));
    await tester.pumpAndSettle();
    expect(find.byType(Hatch), findsOneWidget);

    final add = find.text('إضافة محفوظ من الورقة');
    await tester.ensureVisible(add);
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('paper-juz-27')));
    await tester.pump();
    await tester.tap(find.text('إضافة الجزء ٢٧'));
    await tester.pumpAndSettle();

    expect(h.repository.paperCalls, ['add student-1:JUZ 27']);
    expect(find.text('أُضيف إلى الحفظ'), findsOneWidget);
    // The reloaded record is on screen: juz 27 is striped too.
    expect(find.byType(Hatch), findsNWidgets(2));
  });

  testWidgets('the phone\'s copy cannot be changed from the paper sheet', (
    tester,
  ) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord(
      cachedAt: DateTime.utc(2026, 11, 10, 6),
    );
    await h.pump(tester);
    await tester.tap(find.text('تفاصيل الحفظ'));
    await tester.pumpAndSettle();

    expect(find.byType(MemorizationScreen), findsOneWidget);
    expect(find.text('إضافة محفوظ من الورقة'), findsNothing);
  });

  testWidgets('progress shows paper-history portions labeled من الورق', (
    tester,
  ) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord();
    await h.pump(tester);

    // The key and the bar's stripes name what came from the paper sheet.
    expect(find.text('من الورقة'), findsOneWidget);
    expect(find.byType(Hatch), findsNWidgets(2));

    // The memorization screen stripes the juz entered from the paper.
    await tester.tap(find.text('تفاصيل الحفظ'));
    await tester.pumpAndSettle();
    expect(find.byType(MemorizationScreen), findsOneWidget);
    expect(find.byType(Hatch), findsOneWidget);
  });

  testWidgets('without progress the card is hidden; without attendance so '
      'is the month', (tester) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord(
      noProgress: true,
      noAttendance: true,
    );
    await h.pump(tester);

    expect(find.byType(ProgressCard), findsNothing);
    expect(find.text('الحضور هذا الشهر'), findsNothing);
    expect(find.text('آخر التسميعات'), findsOneWidget);
  });

  testWidgets('no recitations says so', (tester) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord(recitations: const []);
    await h.pump(tester);

    expect(find.text('لا تسميعات بعد'), findsOneWidget);
    expect(find.text('الكل'), findsNothing);
  });

  testWidgets('a recitation still on the phone is marked, and opens', (
    tester,
  ) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord(
      recitations: [recitationOf(unsent: true)],
    );
    await h.pump(tester);

    expect(find.text('بانتظار الإرسال'), findsOneWidget);
    await tester.tap(find.text('${mushaf.surah(78).nameAr} ١ إلى ٤٠'));
    await tester.pumpAndSettle();
    expect(find.byType(RecitationDetailScreen), findsOneWidget);
    expect(find.text('تسميع عمر'), findsOneWidget);
  });

  testWidgets('"الكل" shows with more recitations, and opens the list', (
    tester,
  ) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord(more: true);
    h.repository.pages[null] = RecitationPage(
      items: [
        recitationOf(id: 'x1'),
        recitationOf(id: 'x2'),
      ],
      next: null,
    );
    await h.pump(tester);

    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();

    expect(find.byType(AllRecitationsScreen), findsOneWidget);
    expect(find.text('كل التسميعات'), findsOneWidget);
  });

  testWidgets('"الكل" shows with more than three recitations loaded', (
    tester,
  ) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord(
      recitations: [
        for (var i = 0; i < 4; i++)
          recitationOf(id: 'r$i', at: DateTime.utc(2026, 11, 10 - i, 7)),
      ],
    );
    await h.pump(tester);

    expect(find.text('الكل'), findsOneWidget);
    expect(find.text('الثلاثاء ٣ نوفمبر، صفحتان، بلا أخطاء'), findsNothing);
  });

  testWidgets('loading shows the shimmer under the real header', (
    tester,
  ) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord();
    h.repository.loadGate = Completer();
    await h.pump(tester, settle: false);

    expect(find.byType(Shimmer), findsOneWidget);
    expect(find.text('عمر يوسف'), findsOneWidget);
    expect(find.text('آخر التسميعات'), findsNothing);
  });

  testWidgets('a failed first load shows the failure view, and its retry '
      'loads the record', (tester) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord();
    h.repository.loadFailures['student-1'] = [const RecordOffline()];
    await h.pump(tester);

    expect(find.byType(FailureView), findsOneWidget);
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    expect(find.byType(FailureView), findsNothing);
    expect(find.text('آخر التسميعات'), findsOneWidget);
  });

  testWidgets('a retry that fails again drops the snackbar', (tester) async {
    final h = RecordHarness(mushaf);
    h.repository.loadFailures['student-1'] = [
      const RecordOffline(),
      const RecordRefused('NOT_ALLOWED'),
    ];
    await h.pump(tester);

    await tester.tap(find.text('إعادة المحاولة'));
    await tester.pumpAndSettle();

    expect(find.byType(FailureView), findsOneWidget);
    expect(find.byType(SunbulaSnackbar), findsOneWidget);
    await tester.pump(SunbulaSnackbar.duration);
    await tester.pumpAndSettle();
  });

  testWidgets('teacher offline sees cached record with last-updated time', (
    tester,
  ) async {
    final h = RecordHarness(mushaf);
    // 05:15Z is 8:15 in Damascus, the same day.
    h.repository.records['student-1'] = omarRecord(
      cachedAt: DateTime.utc(2026, 11, 10, 5, 15),
    );
    await h.pump(tester);

    expect(find.byType(StaleDataBanner), findsOneWidget);
    expect(find.text('تعرض آخر بيانات محفوظة'), findsOneWidget);
    expect(find.text('آخر تحديث: اليوم ٨:١٥ ص'), findsOneWidget);
    // The copy has no attendance; the rest stays.
    expect(find.text('الحضور هذا الشهر'), findsNothing);
    expect(find.text('آخر التسميعات'), findsOneWidget);
    expect(find.byType(ProgressCard), findsOneWidget);

    // Still offline: the card stays, and the snackbar says so.
    await tester.tap(find.text('تحديث'));
    await tester.pumpAndSettle();
    expect(find.byType(StaleDataBanner), findsOneWidget);
    expect(find.byType(SunbulaSnackbar), findsOneWidget);
    await tester.pump(SunbulaSnackbar.duration);
    await tester.pumpAndSettle();

    // Back online: the card and the line go.
    h.repository.records['student-1'] = omarRecord();
    await tester.tap(find.text('تحديث'));
    await tester.pumpAndSettle();
    expect(find.byType(StaleDataBanner), findsNothing);
    expect(find.textContaining('آخر تحديث'), findsNothing);
    expect(find.text('الحضور هذا الشهر'), findsOneWidget);
  });

  testWidgets('a copy from an earlier day names the day', (tester) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord(
      cachedAt: DateTime.utc(2026, 11, 7, 5, 15),
    );
    await h.pump(tester);

    expect(find.text('آخر تحديث: السبت ٧ نوفمبر ٨:١٥ ص'), findsOneWidget);
  });

  testWidgets('pulling the record down loads it again', (tester) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord();
    await h.pump(tester);
    expect(h.repository.loads, hasLength(1));

    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    expect(h.repository.loads, hasLength(2));
  });

  testWidgets('back returns to the screen below', (tester) async {
    final h = RecordHarness(mushaf);
    h.repository.records['student-1'] = omarRecord();
    await h.pump(tester);

    await tester.tap(find.byKey(const ValueKey('header-back')));
    await tester.pumpAndSettle();

    expect(find.text(homeText), findsOneWidget);
  });
}
