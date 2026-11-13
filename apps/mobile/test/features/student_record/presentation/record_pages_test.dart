import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/motion/sunbula_motion.dart';
import 'package:sunbula/core/design/feedback/failure_view.dart';
import 'package:sunbula/core/design/feedback/shimmer.dart';
import 'package:sunbula/core/design/feedback/sunbula_snackbar.dart';
import 'package:sunbula/core/design/widgets/outline_button.dart';
import 'package:sunbula/core/design/widgets/primary_button.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/presentation/mushaf_page_view.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/fallback_renderer.dart';
import 'package:sunbula/features/student_record/domain/student_record.dart';
import 'package:sunbula/features/student_record/domain/student_record_repository.dart';
import 'package:sunbula/features/student_record/presentation/all_recitations_bloc.dart';
import 'package:sunbula/features/student_record/presentation/all_recitations_screen.dart';
import 'package:sunbula/features/student_record/presentation/memorization_bloc.dart';
import 'package:sunbula/features/student_record/presentation/memorization_screen.dart';
import 'package:sunbula/features/student_record/presentation/paper_sheet.dart';
import 'package:sunbula/features/student_record/presentation/recitation_detail_bloc.dart';
import 'package:sunbula/features/student_record/presentation/recitation_detail_screen.dart';
import 'package:sunbula/features/student_record/presentation/widgets/hatch.dart';
import 'package:sunbula/features/student_record/presentation/widgets/juz_arch.dart';

import '../../../helpers/golden_harness.dart';
import 'student_record_fakes.dart';
import 'student_record_harness.dart';

void main() {
  late AssetMushafRepository mushaf;
  late FakeStudentRecordRepository repository;

  setUpAll(() async => mushaf = await loadMushaf());
  setUp(() {
    repository = FakeStudentRecordRepository();
    registerStudentRecordFakes(repository, mushaf: mushaf);
  });

  Future<void> pumpOver(
    WidgetTester tester,
    Widget screen, {
    double textScale = 1.0,
  }) async {
    await pumpPhone(
      tester,
      const Scaffold(body: Center(child: Text(homeText))),
      textScale: textScale,
      height: 690,
      topInset: 28,
      bottomInset: 20,
    );
    Navigator.of(
      tester.element(find.text(homeText)),
    ).push<void>(MaterialPageRoute(builder: (_) => screen));
    await tester.pumpAndSettle();
  }

  group('memorization', () {
    Future<void> pumpMemorization(
      WidgetTester tester, {
      CurrentStudentRecord? record,
      double textScale = 1.0,
    }) => pumpOver(
      tester,
      MemorizationScreen(record: record ?? omarRecord(), mushaf: mushaf),
      textScale: textScale,
    );

    testWidgets('shows the student, the thirty juz and no surahs until one '
        'is tapped', (tester) async {
      await pumpMemorization(tester);

      expect(find.text('الحفظ'), findsOneWidget);
      expect(find.text('عمر يوسف، ٥١ صفحة'), findsOneWidget);
      expect(find.text('الأجزاء'), findsOneWidget);
      expect(find.text('اضغط على جزء لترى سوره'), findsOneWidget);
      expect(find.byType(JuzArch), findsNWidgets(30));
      expect(find.byKey(const ValueKey('juz-detail')), findsNothing);
      // Juz 30 came from the paper sheet.
      expect(find.byType(Hatch), findsOneWidget);
    });

    for (final scale in [1.0, 1.3]) {
      testWidgets('tapping a juz lists its surahs with their status at '
          'text scale $scale', (tester) async {
        await pumpMemorization(tester, textScale: scale);

        await tester.tap(find.widgetWithText(JuzArch, '٢٨'));
        await tester.pumpAndSettle();

        expect(find.text('الجزء ٢٨'), findsOneWidget);
        expect(find.text('٨ من ٢٠ صفحة'), findsOneWidget);
        expect(find.text(mushaf.surah(58).nameAr), findsOneWidget);
        expect(find.text('يُعاد التسميع'), findsOneWidget);
        expect(find.text('محفوظة'), findsNWidgets(2));
        expect(find.text('بعضها محفوظ'), findsOneWidget);
        expect(find.text('لم تُحفظ بعد'), findsNWidgets(5));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('tapping another juz moves the list, tapping it again '
        'closes it', (tester) async {
      await pumpMemorization(tester);

      await tester.tap(find.widgetWithText(JuzArch, '٢٨'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(JuzArch, '٣٠'));
      await tester.pumpAndSettle();
      expect(find.text('الجزء ٣٠'), findsOneWidget);
      expect(find.text('الجزء ٢٨'), findsNothing);
      expect(find.text('٢٣ من ٢٣ صفحة'), findsOneWidget);

      await tester.tap(find.widgetWithText(JuzArch, '٣٠'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('juz-detail')), findsNothing);
    });

    testWidgets('a surah from the paper sheet says so', (tester) async {
      await pumpMemorization(
        tester,
        record: omarRecord(paper: const [PaperPortion(PaperKind.surah, 59)]),
      );

      await tester.tap(find.widgetWithText(JuzArch, '٢٨'));
      await tester.pumpAndSettle();

      expect(find.text('من الورقة'), findsOneWidget);
    });

    testWidgets('a bloc given by the test drives the screen', (tester) async {
      final bloc = MemorizationBloc(record: omarRecord(), mushaf: mushaf)
        ..add(const JuzTapped(29));
      await pumpOver(
        tester,
        MemorizationScreen(record: omarRecord(), mushaf: mushaf, bloc: bloc),
      );

      expect(find.text('الجزء ٢٩'), findsOneWidget);
    });
  });

  group('paper sheet', () {
    late List<String> calls;
    RecordError? failure;

    PaperActions actions() => PaperActions(
      add: (portions) async {
        calls.add(
          'add ${portions.map((p) => '${p.kind.wireName} ${p.number}').join(',')}',
        );
        return failure;
      },
      remove: (entryId) async {
        calls.add('remove $entryId');
        return failure;
      },
    );

    setUp(() {
      calls = [];
      failure = null;
    });

    Future<void> pumpWithPaper(
      WidgetTester tester, {
      CurrentStudentRecord? record,
      bool editable = true,
    }) => pumpOver(
      tester,
      MemorizationScreen(
        record: record ?? omarRecord(),
        mushaf: mushaf,
        paper: editable ? actions() : null,
      ),
    );

    Future<void> openSheet(WidgetTester tester) async {
      final add = find.widgetWithText(PrimaryButton, 'إضافة محفوظ من الورقة');
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
    }

    PrimaryButton submit(WidgetTester tester) => tester.widget<PrimaryButton>(
      find.descendant(
        of: find.byType(PaperSheet),
        matching: find.byType(PrimaryButton),
      ),
    );

    testWidgets('without the right to edit there is no paper button', (
      tester,
    ) async {
      await pumpWithPaper(tester, editable: false);

      expect(find.text('إضافة محفوظ من الورقة'), findsNothing);
    });

    testWidgets('a juz is chosen and added, counted ones cannot be', (
      tester,
    ) async {
      await pumpWithPaper(tester);
      await openSheet(tester);

      expect(submit(tester).label, 'اختر ما حفظه الطالب');
      expect(submit(tester).onPressed, isNull);

      // Juz 30 is from the paper sheet already.
      await tester.tap(find.byKey(const ValueKey('paper-juz-30')));
      await tester.pump();
      expect(submit(tester).onPressed, isNull);

      await tester.tap(find.byKey(const ValueKey('paper-juz-27')));
      await tester.pump();
      expect(submit(tester).label, 'إضافة الجزء ٢٧');
      await tester.tap(find.byKey(const ValueKey('paper-juz-26')));
      await tester.pump();
      expect(submit(tester).label, 'إضافة جزأين');

      await tester.tap(find.text('إضافة جزأين'));
      await tester.pumpAndSettle();

      expect(calls, ['add JUZ 26,JUZ 27']);
      expect(find.byType(PaperSheet), findsNothing);
      expect(find.text('أُضيف إلى الحفظ'), findsOneWidget);
    });

    testWidgets('a surah is found by name and added', (tester) async {
      await pumpWithPaper(tester);
      await openSheet(tester);

      await tester.tap(find.byKey(const ValueKey('paper-kind-SURAH')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(PaperSheet),
          matching: find.byType(EditableText),
        ),
        'يس',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('paper-surah-36')));
      await tester.pump();

      expect(submit(tester).label, 'إضافة سورة ${mushaf.surah(36).nameAr}');
      await tester.tap(find.byWidget(submit(tester)));
      await tester.pumpAndSettle();

      expect(calls, ['add SURAH 36']);
    });

    testWidgets('a save that fails says why', (tester) async {
      failure = const RecordOffline();
      await pumpWithPaper(tester);
      await openSheet(tester);

      await tester.tap(find.byKey(const ValueKey('paper-juz-27')));
      await tester.pump();
      await tester.tap(find.text('إضافة الجزء ٢٧'));
      await tester.pumpAndSettle();

      expect(calls, ['add JUZ 27']);
      expect(find.text('أُضيف إلى الحفظ'), findsNothing);
      expect(find.byType(SunbulaSnackbar), findsOneWidget);
    });

    testWidgets('a juz from the paper sheet is removed after asking', (
      tester,
    ) async {
      await pumpWithPaper(
        tester,
        record: omarRecord(
          paper: const [PaperPortion(PaperKind.juz, 30, entryId: 'p-1')],
        ),
      );
      await tester.tap(find.widgetWithText(JuzArch, '٣٠'));
      await tester.pumpAndSettle();

      final remove = find.widgetWithText(TextButton, 'حذف');
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(find.text('حذف الجزء ٣٠ من الورقة؟'), findsOneWidget);

      await tester.tap(find.widgetWithText(OutlineButton, 'إلغاء'));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);

      await tester.tap(remove);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'حذف'));
      await tester.pumpAndSettle();

      expect(calls, ['remove p-1']);
      expect(find.text('حُذف من الورقة'), findsOneWidget);
    });

    testWidgets('an entry the server has not saved cannot be removed', (
      tester,
    ) async {
      await pumpWithPaper(tester);
      await tester.tap(find.widgetWithText(JuzArch, '٣٠'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextButton, 'حذف'), findsNothing);
    });
  });

  group('recitation detail', () {
    Future<RecordedRecitation> twoPages() async {
      final first = await mushaf.page(582);
      final second = await mushaf.page(583);
      return recitationOf(
        mistakes: [
          (word: first.lines[3].words[1].ref, type: MistakeType.forgot),
          (word: first.lines[6].words[0].ref, type: MistakeType.diacritics),
          (word: second.lines[2].words[0].ref, type: MistakeType.forgot),
        ],
      );
    }

    Future<void> pumpDetail(
      WidgetTester tester, {
      RecordedRecitation? recitation,
      String? id,
      String? name = 'عمر يوسف',
      double textScale = 1.0,
    }) => pumpOver(
      tester,
      RecitationDetailScreen(
        studentId: 'student-1',
        studentName: name,
        recitation: recitation,
        recitationId: id,
        renderer: const FallbackRenderer(),
      ),
      textScale: textScale,
    );

    for (final scale in [1.0, 1.3]) {
      testWidgets('the page with its mistakes, the key and the pager at '
          'text scale $scale', (tester) async {
        await pumpDetail(
          tester,
          recitation: await twoPages(),
          textScale: scale,
        );

        expect(find.text('تسميع عمر'), findsOneWidget);
        expect(find.text('الثلاثاء ١٠ نوفمبر، جيد جدًا'), findsOneWidget);
        expect(find.byType(MushafPageView), findsOneWidget);
        // Page 1: one forgot and one diacritics.
        expect(find.text('نسيان ١'), findsOneWidget);
        expect(find.text('تشكيل ١'), findsOneWidget);
        expect(find.text('صفحة ١ من ٢'), findsOneWidget);
        expect(
          tester
              .widget<OutlinedButton>(
                find.widgetWithText(OutlinedButton, 'السابقة'),
              )
              .onPressed,
          isNull,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('التالية moves to the second page, with its own key', (
      tester,
    ) async {
      await pumpDetail(tester, recitation: await twoPages());

      await tester.tap(find.text('التالية'));
      await tester.pumpAndSettle();

      expect(find.text('صفحة ٢ من ٢'), findsOneWidget);
      expect(find.text('نسيان ١'), findsOneWidget);
      expect(find.text('تشكيل ١'), findsNothing);
      expect(
        tester
            .widget<OutlinedButton>(
              find.widgetWithText(OutlinedButton, 'التالية'),
            )
            .onPressed,
        isNull,
      );

      await tester.tap(find.text('السابقة'));
      await tester.pumpAndSettle();
      expect(find.text('صفحة ١ من ٢'), findsOneWidget);
    });

    testWidgets('one page has no pager, and no mistakes says so', (
      tester,
    ) async {
      await pumpDetail(tester, recitation: recitationOf(pages: const [582]));

      expect(find.text('السابقة'), findsNothing);
      expect(find.textContaining('صفحة ١ من'), findsNothing);
      expect(find.text('لا أخطاء في هذه الصفحة'), findsOneWidget);
    });

    testWidgets('a repeat grade is named in the header', (tester) async {
      await pumpDetail(
        tester,
        recitation: recitationOf(
          pages: const [582],
          grade: RecitationGrade.repeat,
        ),
      );

      expect(find.text('الثلاثاء ١٠ نوفمبر، يُعاد'), findsOneWidget);
    });

    testWidgets('by ids: shimmer first, then the page with the student\'s '
        'name looked up', (tester) async {
      repository.byId['r-1'] = recitationOf(pages: const [582]);
      repository.records['student-1'] = omarRecord();
      final gate = repository.loadGate = Completer<void>();
      await pumpPhone(
        tester,
        const Scaffold(body: Center(child: Text(homeText))),
        textScale: 1,
        height: 690,
        topInset: 28,
      );
      Navigator.of(tester.element(find.text(homeText))).push<void>(
        MaterialPageRoute(
          builder: (_) => const RecitationDetailScreen(
            studentId: 'student-1',
            recitationId: 'r-1',
            renderer: FallbackRenderer(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(Shimmer), findsOneWidget);
      expect(find.text('تسميع'), findsOneWidget);

      gate.complete();
      await tester.pump();
      await tester.pump(SunbulaMotion.base ~/ 2);
      // The placeholder gives way with a cross-fade, not in one frame.
      expect(find.byType(Shimmer), findsOneWidget);
      expect(find.byType(MushafPageView), findsOneWidget);
      await tester.pumpAndSettle();

      expect(find.byType(Shimmer), findsNothing);
      expect(find.text('تسميع عمر'), findsOneWidget);
      expect(find.byType(MushafPageView), findsOneWidget);
    });

    testWidgets('by ids: a recitation that cannot be loaded shows the '
        'failure view, and the retry loads it', (tester) async {
      repository.byId['r-1'] = recitationOf(pages: const [582]);
      repository.failNextLookup = const RecordOffline();
      await pumpDetail(tester, id: 'r-1');

      expect(find.byType(FailureView), findsOneWidget);
      expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(find.byType(FailureView), findsNothing);
      expect(find.byType(MushafPageView), findsOneWidget);
    });

    testWidgets('a retry that fails again drops the snackbar', (tester) async {
      await pumpDetail(tester, id: 'missing');
      expect(find.byType(FailureView), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(find.byType(FailureView), findsOneWidget);
      expect(find.byType(SunbulaSnackbar), findsOneWidget);
      await tester.pump(SunbulaSnackbar.duration);
      await tester.pumpAndSettle();
    });

    testWidgets('a bloc given by the test drives the screen', (tester) async {
      final bloc = RecitationDetailBloc(
        repository: repository,
        studentId: 'student-1',
        mushaf: Future.value(mushaf),
        recitation: recitationOf(pages: const [582]),
        studentName: 'سارة يوسف',
      )..add(const RecitationDetailStarted());
      await pumpOver(
        tester,
        RecitationDetailScreen(
          studentId: 'student-1',
          bloc: bloc,
          renderer: const FallbackRenderer(),
        ),
      );

      expect(find.text('تسميع سارة'), findsOneWidget);
    });
  });

  group('all recitations', () {
    List<RecordedRecitation> items(String prefix, int n) => [
      for (var i = 0; i < n; i++)
        recitationOf(
          id: '$prefix$i',
          at: DateTime.utc(2026, 11, 10).subtract(Duration(days: i)),
        ),
    ];

    testWidgets('lists the first page and loads the next when the end is '
        'reached', (tester) async {
      repository.pages[null] = RecitationPage(
        items: items('a', 14),
        next: 'c1',
      );
      repository.pages['c1'] = RecitationPage(items: items('b', 3), next: null);
      await pumpOver(
        tester,
        const AllRecitationsScreen(
          studentId: 'student-1',
          studentName: 'عمر يوسف',
        ),
      );
      expect(find.text('كل التسميعات'), findsOneWidget);
      expect(repository.cursors, [null]);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();

      expect(repository.cursors, [null, 'c1']);
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      expect(repository.cursors, [null, 'c1']);
    });

    testWidgets('a failed next page offers a retry', (tester) async {
      repository.pages[null] = RecitationPage(
        items: items('a', 14),
        next: 'c1',
      );
      repository.pages['c1'] = RecitationPage(items: items('b', 1), next: null);
      await pumpOver(
        tester,
        const AllRecitationsScreen(
          studentId: 'student-1',
          studentName: 'عمر يوسف',
        ),
      );
      repository.failNextPage = const RecordOffline();

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      await tester.ensureVisible(find.text('إعادة المحاولة'));
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(find.text('إعادة المحاولة'), findsNothing);
      expect(repository.cursors, [null, 'c1', 'c1']);
    });

    testWidgets('a failed first page shows the failure view', (tester) async {
      repository.failNextPage = const RecordOffline();
      repository.pages[null] = RecitationPage(items: items('a', 2), next: null);
      await pumpOver(
        tester,
        const AllRecitationsScreen(
          studentId: 'student-1',
          studentName: 'عمر يوسف',
        ),
      );
      expect(find.byType(FailureView), findsOneWidget);

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(find.byType(FailureView), findsNothing);
    });

    testWidgets('a row opens the recitation', (tester) async {
      repository.pages[null] = RecitationPage(items: items('a', 2), next: null);
      await pumpOver(
        tester,
        const AllRecitationsScreen(
          studentId: 'student-1',
          studentName: 'عمر يوسف',
        ),
      );

      await tester.tap(find.text('${mushaf.surah(78).nameAr} ١ إلى ٤٠').first);
      await tester.pumpAndSettle();

      expect(find.byType(RecitationDetailScreen), findsOneWidget);
    });

    testWidgets('a bloc given by the test drives the screen', (tester) async {
      repository.pages[null] = RecitationPage(items: items('a', 1), next: null);
      final bloc = AllRecitationsBloc(
        repository: repository,
        studentId: 'student-1',
        mushaf: Future.value(mushaf),
      )..add(const AllRecitationsStarted());
      await pumpOver(
        tester,
        AllRecitationsScreen(
          studentId: 'student-1',
          studentName: 'عمر يوسف',
          bloc: bloc,
        ),
      );

      expect(find.byType(FailureView), findsNothing);
    });
  });
}
