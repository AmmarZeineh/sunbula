import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/primary_button.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/mistake_colors.dart';
import 'package:sunbula/features/recitation/presentation/recitation_bloc.dart';
import 'package:sunbula/features/recitation/presentation/recitation_screen.dart';
import 'package:sunbula/features/recitation/presentation/recitation_summary_sheet.dart';

import '../../../helpers/reported_errors.dart';
import 'recitation_screen_harness.dart';

const _a = WordRef(78, 2, 1);
const _b = WordRef(78, 20, 3);

Finder _text(String text) => find.text(text);

/// A display number of the summary (the page behind has numbers of its own).
Finder _number(String text) => find.byWidgetPredicate(
  (w) => w is Text && w.data == text && w.style?.fontFamily == SunbulaType.kufi,
);

Finder _word(WordRef ref) => find.byKey(ValueKey<WordRef>(ref));

Finder _type(MistakeType type) => find.byKey(ValueKey('mistake-${type.code}'));

RecitationInProgress _progress(RecitationHarness h) =>
    h.bloc.state as RecitationInProgress;

bool _enabled(WidgetTester tester, String label) {
  final button = find.ancestor(
    of: _text(label),
    matching: find.byWidgetPredicate(
      (w) => w is FilledButton || w is OutlinedButton,
    ),
  );
  final widget = tester.widget(button);
  return (widget is FilledButton
          ? widget.onPressed
          : (widget as OutlinedButton).onPressed) !=
      null;
}

void main() {
  late AssetMushafRepository mushaf;
  setUpAll(() async => mushaf = await AssetMushafRepository.load());

  late RecitationHarness h;

  // The harness is made inside the test, in its fake-async zone, where the
  // bloc's events run when the test pumps. Its bloc is not closed: it lives
  // in that zone, which only a pump runs, and the test ends with it.
  void screenTest(
    String description,
    Future<void> Function(WidgetTester tester) body,
  ) => testWidgets(description, (tester) async {
    h = RecitationHarness(mushaf);
    await body(tester);
  });

  group('the start page sheet', () {
    screenTest('opens with the screen and lists the 114 surahs', (
      tester,
    ) async {
      await h.pump(tester);

      expect(_text('من أين يبدأ؟'), findsOneWidget);
      expect(_text('اسم السورة أو رقم الصفحة'), findsOneWidget);
      expect(_text('الفاتحة'), findsOneWidget);
      expect(_text('ص ١'), findsWidgets);
      expect(h.bloc.state, isA<RecitationPicking>());
    });

    for (final query in ['النبأ', 'النبا', 'النَّبَإِ', 'نبا']) {
      screenTest('finds the surah typed as "$query"', (tester) async {
        await h.pump(tester);
        await tester.enterText(find.byType(TextField), query);
        await tester.pump();

        expect(find.byKey(const ValueKey('start-surah-78')), findsOneWidget);
        expect(find.byKey(const ValueKey('start-surah-1')), findsNothing);
        expect(_text('ص ٥٨٢'), findsOneWidget);
      });
    }

    for (final query in ['582', '٥٨٢']) {
      screenTest('shows page 582 for "$query" and opens it', (tester) async {
        await h.pump(tester);
        await tester.enterText(find.byType(TextField), query);
        await tester.pump();

        expect(find.byKey(const ValueKey('start-page')), findsOneWidget);
        expect(_text('صفحة ٥٨٢'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('start-page')));
        await tester.pumpAndSettle();

        expect(_progress(h).draft.firstPage, 582);
        expect(_progress(h).page?.number, 582);
        expect(_text('من أين يبدأ؟'), findsNothing);
      });
    }

    screenTest('a page past 604 matches nothing', (tester) async {
      await h.pump(tester);
      await tester.enterText(find.byType(TextField), '605');
      await tester.pump();

      expect(find.byKey(const ValueKey('start-page')), findsNothing);
      expect(_text('لا توجد نتيجة مطابقة'), findsOneWidget);
    });

    screenTest('tapping a surah opens its start page', (tester) async {
      await h.pump(tester);
      await tester.enterText(find.byType(TextField), 'النبأ');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('start-surah-78')));
      await tester.pumpAndSettle();

      expect(_progress(h).draft.firstPage, 582);
      expect(_text('عمر يوسف'), findsOneWidget);
      expect(_text('يسمّع الآن'), findsOneWidget);
    });

    screenTest('dismissing it without a choice closes the recitation', (
      tester,
    ) async {
      await h.pump(tester);
      await tester.tapAt(const Offset(160, 20));
      await tester.pumpAndSettle();

      expect(find.byType(RecitationScreen), findsNothing);
      expect(_text(classScreenText), findsOneWidget);
      expect(h.bloc.state, isA<RecitationPicking>());
    });
  });

  group('the mistake sheet', () {
    screenTest('tapping a word marks it with the chosen type', (tester) async {
      await h.pump(tester, page: 582);
      await tester.tap(_word(_a));
      await tester.pumpAndSettle();

      expect(_text('النبإ، الآية ٢'), findsOneWidget);
      for (final type in MistakeType.values) {
        expect(_type(type), findsOneWidget);
      }
      expect(_text('إلغاء التعليم'), findsNothing);

      await tester.tap(_type(MistakeType.forgot));
      await tester.pumpAndSettle();

      expect(_progress(h).draft.marks, {_a: MistakeType.forgot});
      expect(_text('نسيان ١'), findsOneWidget);
    });

    screenTest('a marked word opens with its type lit, and can be cleared', (
      tester,
    ) async {
      await h.pump(tester, page: 582);
      h.bloc.add(const WordMarked(_a, MistakeType.tajweed));
      await tester.pumpAndSettle();

      await tester.tap(_word(_a));
      await tester.pumpAndSettle();

      Color labelColor(MistakeType type, String label) => tester
          .widget<Text>(
            find.descendant(of: _type(type), matching: _text(label)),
          )
          .style!
          .color!;
      expect(
        labelColor(MistakeType.tajweed, 'تجويد'),
        mistakeInk(MistakeType.tajweed),
      );
      expect(labelColor(MistakeType.forgot, 'نسيان'), SunbulaColors.ink);

      await tester.tap(_text('إلغاء التعليم'));
      await tester.pumpAndSettle();

      expect(_progress(h).draft.marks, isEmpty);
    });

    screenTest('choosing another type replaces the mark', (tester) async {
      await h.pump(tester, page: 582);
      h.bloc.add(const WordMarked(_a, MistakeType.forgot));
      await tester.pumpAndSettle();
      await tester.tap(_word(_a));
      await tester.pumpAndSettle();
      await tester.tap(_type(MistakeType.prompted));
      await tester.pumpAndSettle();

      expect(_progress(h).draft.marks, {_a: MistakeType.prompted});
    });
  });

  group('turning pages', () {
    screenTest('the next page loads', (tester) async {
      await h.pump(tester, page: 582);
      expect(_enabled(tester, 'الصفحة التالية'), isTrue);

      await tester.tap(_text('الصفحة التالية'));
      await tester.pumpAndSettle();
      expect(_progress(h).page?.number, 583);
    });

    screenTest('the button is off on the last page', (tester) async {
      await h.pump(tester, page: 604);
      expect(_enabled(tester, 'الصفحة التالية'), isFalse);
    });

    screenTest('the button is off while the page loads', (tester) async {
      await h.pump(tester, page: 582);
      h.mushaf.held[583] = Completer<void>();
      h.bloc.add(const NextPageRequested());
      await tester.pump();
      await tester.pump();

      expect(_enabled(tester, 'الصفحة التالية'), isFalse);
      h.mushaf.held[583]!.complete();
      await tester.pumpAndSettle();
      expect(_enabled(tester, 'الصفحة التالية'), isTrue);
    });

    screenTest('a page that fails shows the failure and retries', (
      tester,
    ) async {
      final reported = captureReportedErrors();
      h.mushaf.failing.add(583);
      await h.pump(tester, page: 582);
      await tester.tap(_text('الصفحة التالية'));
      await tester.pumpAndSettle();

      expect(reported, isNotEmpty);
      expect(_text('إعادة المحاولة'), findsOneWidget);

      h.mushaf.failing.clear();
      await tester.tap(_text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(_progress(h).page?.number, 583);
      expect(_text('إعادة المحاولة'), findsNothing);
    });
  });

  group('last time\'s mistakes', () {
    screenTest('the chip and legend show only on a page that has some', (
      tester,
    ) async {
      h.repository.previous[582] = {_a: MistakeType.forgot};
      await h.pump(tester, page: 582);

      expect(_text('الأخطاء السابقة'), findsOneWidget);
      expect(_text('أخطاء التسميع السابق لهذه الصفحة'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('previous-chip')));
      await tester.pumpAndSettle();
      expect(_progress(h).showPrevious, isFalse);
      expect(_text('أخطاء التسميع السابق لهذه الصفحة'), findsNothing);
      expect(_text('الأخطاء السابقة'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('previous-chip')));
      await tester.pumpAndSettle();
      expect(_text('أخطاء التسميع السابق لهذه الصفحة'), findsOneWidget);

      await tester.tap(_text('الصفحة التالية'));
      await tester.pumpAndSettle();
      expect(_text('الأخطاء السابقة'), findsNothing);
      expect(_text('أخطاء التسميع السابق لهذه الصفحة'), findsNothing);
    });
  });

  group('last time\'s mistakes chip size', () {
    screenTest('its tap target is at least 48 by 48', (tester) async {
      h.repository.previous[582] = {_a: MistakeType.forgot};
      await h.pump(tester, page: 582);

      final size = tester.getSize(find.byKey(const ValueKey('previous-chip')));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });

  group('leaving', () {
    screenTest('with nothing done it just closes', (tester) async {
      await h.pump(tester, page: 582);
      await tester.tap(find.byKey(const ValueKey('recitation-close')));
      await tester.pumpAndSettle();

      expect(_text('تجاهل هذا التسميع؟'), findsNothing);
      expect(find.byType(RecitationScreen), findsNothing);
    });

    screenTest('system back with nothing done just closes', (tester) async {
      await h.pump(tester, page: 582);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(_text('تجاهل هذا التسميع؟'), findsNothing);
      expect(find.byType(RecitationScreen), findsNothing);
    });

    for (final viaBack in [false, true]) {
      screenTest(
        'with progress it asks first (${viaBack ? 'system back' : '✕'})',
        (tester) async {
          await h.pump(tester, page: 582);
          h.bloc.add(const WordMarked(_a, MistakeType.forgot));
          await tester.pumpAndSettle();

          Future<void> leave() async {
            if (viaBack) {
              await tester.binding.handlePopRoute();
            } else {
              await tester.tap(find.byKey(const ValueKey('recitation-close')));
            }
            await tester.pumpAndSettle();
          }

          await leave();
          expect(_text('تجاهل هذا التسميع؟'), findsOneWidget);
          await tester.tap(_text('متابعة التسميع'));
          await tester.pumpAndSettle();
          expect(find.byType(RecitationScreen), findsOneWidget);
          expect(_progress(h).draft.marks, isNotEmpty);

          await leave();
          await tester.tap(_text('تجاهل'));
          await tester.pumpAndSettle();
          expect(find.byType(RecitationScreen), findsNothing);
          expect(_text(classScreenText), findsOneWidget);
        },
      );
    }
  });

  group('the summary', () {
    Future<void> openSummary(WidgetTester tester) async {
      await tester.tap(_text('إنهاء التسميع'));
      await tester.pumpAndSettle();
    }

    screenTest('shows the range, the pages and the mistakes by type', (
      tester,
    ) async {
      await h.pump(tester, page: 582);
      h.bloc
        ..add(const NextPageRequested())
        ..add(const WordMarked(_a, MistakeType.forgot))
        ..add(const WordMarked(_b, MistakeType.forgot))
        ..add(const WordMarked(WordRef(79, 3, 1), MistakeType.hesitation));
      await tester.pumpAndSettle();
      await openSummary(tester);

      expect(_text('ختام التسميع'), findsOneWidget);
      expect(_text('عمر يوسف'), findsWidgets);
      expect(_text('من النبإ ١ إلى النازعات ١٥'), findsOneWidget);
      expect(_text('صفحتان'), findsOneWidget);
      expect(_number('٣'), findsOneWidget);
      expect(_text('أخطاء'), findsOneWidget);
      // Once in the summary, once in the header of the screen under it.
      expect(_text('نسيان ٢'), findsNWidgets(2));
      expect(_text('تردّد ١'), findsNWidgets(2));
      for (final grade in ['ممتاز', 'جيد جدًا', 'جيد', 'يُعاد']) {
        expect(_text(grade), findsOneWidget);
      }
    });

    screenTest('saving needs a grade', (tester) async {
      await h.pump(tester, page: 582);
      await openSummary(tester);
      expect(_enabled(tester, 'حفظ وإرسال للأهل'), isFalse);

      await tester.tap(find.byKey(const ValueKey('grade-GOOD')));
      await tester.pumpAndSettle();
      expect(_progress(h).draft.grade, RecitationGrade.good);
      expect(_enabled(tester, 'حفظ وإرسال للأهل'), isTrue);
    });

    screenTest('a note over 1000 characters blocks saving', (tester) async {
      await h.pump(tester, page: 582);
      await openSummary(tester);
      await tester.tap(find.byKey(const ValueKey('grade-GOOD')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'ن' * 1001);
      await tester.pumpAndSettle();
      expect(_text('الملاحظة أطول من المسموح'), findsOneWidget);
      expect(_text('١٬٠٠١ / ١٬٠٠٠'), findsOneWidget);
      expect(_enabled(tester, 'حفظ وإرسال للأهل'), isFalse);

      await tester.enterText(find.byType(TextField), 'ن' * 1000);
      await tester.pumpAndSettle();
      expect(_text('الملاحظة أطول من المسموح'), findsNothing);
      expect(_enabled(tester, 'حفظ وإرسال للأهل'), isTrue);
    });

    screenTest('saving goes back to the class with a snackbar', (tester) async {
      await h.pump(tester, page: 582);
      h.bloc.add(const WordMarked(_a, MistakeType.forgot));
      await tester.pumpAndSettle();
      await openSummary(tester);
      await tester.tap(find.byKey(const ValueKey('grade-EXCELLENT')));
      await tester.enterText(find.byType(TextField), 'أحسن');
      await tester.pumpAndSettle();

      await tester.tap(_text('حفظ وإرسال للأهل'));
      await tester.pumpAndSettle();

      expect(h.repository.saved, hasLength(1));
      expect(h.repository.saved.single.note, 'أحسن');
      expect(find.byType(RecitationScreen), findsNothing);
      expect(_text(classScreenText), findsOneWidget);
      expect(_text('حُفظ التسميع'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    screenTest('a failed save stays on the summary with a snackbar', (
      tester,
    ) async {
      final reported = captureReportedErrors();
      await h.pump(tester, page: 582);
      await openSummary(tester);
      await tester.tap(find.byKey(const ValueKey('grade-GOOD')));
      await tester.pumpAndSettle();
      h.repository.failNextSave = StateError('full');

      await tester.tap(_text('حفظ وإرسال للأهل'));
      await tester.pumpAndSettle();

      expect(reported, hasLength(1));
      expect(_text('ختام التسميع'), findsOneWidget);
      expect(_text('حدث خطأ غير متوقع. حاول مرة أخرى.'), findsOneWidget);
      expect(_enabled(tester, 'حفظ وإرسال للأهل'), isTrue);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    screenTest('a double tap on finish opens one summary', (tester) async {
      await h.pump(tester, page: 582);

      // The second tap's handler runs with no frame in between, as when it
      // is already on its way.
      final finish = tester.widget<PrimaryButton>(
        find.widgetWithText(PrimaryButton, 'إنهاء التسميع'),
      );
      finish.onPressed!();
      finish.onPressed!();
      await tester.pumpAndSettle();
      expect(find.byType(RecitationSummarySheet), findsOneWidget);

      // One sheet was opened: closing it once is back on the page.
      await tester.tap(find.bySemanticsLabel('إغلاق').last);
      await tester.pumpAndSettle();
      expect(find.byType(RecitationSummarySheet), findsNothing);
      expect(_text('إنهاء التسميع'), findsOneWidget);
    });

    screenTest('closing it goes back to the page with the draft kept', (
      tester,
    ) async {
      await h.pump(tester, page: 582);
      await openSummary(tester);
      await tester.tap(find.bySemanticsLabel('إغلاق').last);
      await tester.pumpAndSettle();

      expect(_text('ختام التسميع'), findsNothing);
      expect(_text('إنهاء التسميع'), findsOneWidget);
    });
  });

  group('the range sheet', () {
    Future<void> openRange(WidgetTester tester) async {
      await tester.tap(_text('إنهاء التسميع'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('edit-range')));
      await tester.pumpAndSettle();
    }

    Future<void> tapTimes(WidgetTester tester, Key key, int times) async {
      for (var i = 0; i < times; i++) {
        await tester.tap(find.byKey(key));
        await tester.pump();
      }
      await tester.pumpAndSettle();
    }

    screenTest('starts at the recited range', (tester) async {
      await h.pump(tester, page: 582);
      await openRange(tester);

      expect(_text('تحديد المقطع'), findsOneWidget);
      expect(_text('من'), findsOneWidget);
      expect(_text('إلى'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('range-to')),
          matching: _text('٣٠'),
        ),
        findsOneWidget,
      );
    });

    screenTest('the steppers say which end they move', (tester) async {
      await h.pump(tester, page: 582);
      final semantics = tester.ensureSemantics();
      await openRange(tester);

      expect(find.bySemanticsLabel('من، الآية التالية'), findsOneWidget);
      expect(find.bySemanticsLabel('إلى، الآية السابقة'), findsOneWidget);
      expect(find.bySemanticsLabel('إلى ٣٠'), findsOneWidget);
      semantics.dispose();
    });

    screenTest('applies the range and tells how many marks fell outside', (
      tester,
    ) async {
      await h.pump(tester, page: 582);
      h.bloc
        ..add(const WordMarked(_a, MistakeType.forgot))
        ..add(const WordMarked(_b, MistakeType.diacritics));
      await tester.pumpAndSettle();
      await openRange(tester);

      await tapTimes(tester, const ValueKey('إلى-less'), 14);
      await tester.tap(_text('تم'));
      await tester.pumpAndSettle();

      expect(_progress(h).draft.editedRange?.to, AyahRef(78, 16));
      expect(_progress(h).draft.marks, {_a: MistakeType.forgot});
      expect(_text('أُزيل خطأ واحد خارج المقطع'), findsOneWidget);
      expect(_text('من النبإ ١ إلى النبإ ١٦'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    screenTest('the ayah stops at the surah\'s last', (tester) async {
      await h.pump(tester, page: 582);
      await openRange(tester);

      await tapTimes(tester, const ValueKey('إلى-more'), 12);
      expect(_text('٤٠'), findsOneWidget);
      expect(
        tester
            .widget<InkWell>(
              find.descendant(
                of: find.byKey(const ValueKey('إلى-more')),
                matching: find.byType(InkWell),
              ),
            )
            .onTap,
        isNull,
      );
    });

    screenTest('from after to is not allowed', (tester) async {
      await h.pump(tester, page: 582);
      await openRange(tester);

      await tapTimes(tester, const ValueKey('إلى-less'), 29);
      expect(_enabled(tester, 'تم'), isTrue);
      await tapTimes(tester, const ValueKey('من-more'), 1);

      expect(_text('بداية المقطع بعد نهايته'), findsOneWidget);
      expect(_enabled(tester, 'تم'), isFalse);
    });

    screenTest('another surah keeps the ayah within it', (tester) async {
      await h.pump(tester, page: 582);
      await openRange(tester);

      await tester.tap(find.byKey(const ValueKey('إلى-surah')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('١٠٣. العصر'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('١٠٣. العصر').last);
      await tester.pumpAndSettle();

      // العصر has 3 ayahs; the 30 is brought down to 3.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('range-to')),
          matching: _text('٣'),
        ),
        findsOneWidget,
      );
      await tester.tap(_text('تم'));
      await tester.pumpAndSettle();
      expect(_progress(h).draft.editedRange?.to, AyahRef(103, 3));
    });
  });
}
