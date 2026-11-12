import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/recitation/presentation/recitation_bloc.dart';

import '../../../helpers/golden_harness.dart';
import 'recitation_screen_harness.dart';

const _goldens = '../../../goldens';

void main() {
  late AssetMushafRepository mushaf;
  setUpAll(() async => mushaf = await AssetMushafRepository.load());

  for (final scale in kTextScales) {
    final tag = scaleTag(scale);

    // Two marks as in the mockup, and last time's mistakes on two other
    // words of page 582.
    Future<RecitationHarness> pageWithMarks(WidgetTester tester) async {
      final h = RecitationHarness(mushaf);
      final page = await mushaf.page(582);
      h.repository.previous[582] = {
        page.lines[4].words[1].ref: MistakeType.forgot,
        page.lines[8].words[0].ref: MistakeType.tajweed,
      };
      await h.pump(tester, page: 582, textScale: scale);
      h.bloc
        ..add(WordMarked(page.lines[3].words[1].ref, MistakeType.forgot))
        ..add(WordMarked(page.lines[6].words[0].ref, MistakeType.diacritics));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('recitation page 582 at text scale $scale', (tester) async {
      await pageWithMarks(tester);

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/recitation_page_582_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('recitation mistake sheet at text scale $scale', (
      tester,
    ) async {
      await pageWithMarks(tester);
      final page = await mushaf.page(582);
      await tester.tap(
        find.byKey(ValueKey<WordRef>(page.lines[6].words[0].ref)),
      );
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/recitation_mistake_sheet_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('recitation summary at text scale $scale', (tester) async {
      final h = await pageWithMarks(tester);
      final page = await mushaf.page(582);
      h.bloc
        ..add(const NextPageRequested())
        ..add(WordMarked(page.lines[9].words[0].ref, MistakeType.hesitation))
        ..add(const GradeChosen(RecitationGrade.veryGood))
        ..add(
          const NoteChanged('أحسن عمر اليوم، يحتاج مراجعة الآيات ٦ إلى ١١'),
        );
      await tester.pumpAndSettle();
      await tester.tap(find.text('إنهاء التسميع'));
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/recitation_summary_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('recitation start page sheet at text scale $scale', (
      tester,
    ) async {
      await RecitationHarness(mushaf).pump(tester, textScale: scale);

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/recitation_start_sheet_$tag.png'),
      );
    }, tags: 'golden');
  }
}
