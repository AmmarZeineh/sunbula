import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/format/arabic_format.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_line.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/mushaf/presentation/mushaf_page_view.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/fallback_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/glyph_exact_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/page_font_loader.dart';

import '../../../helpers/golden_harness.dart';

const double _height = 560;

void main() {
  late AssetMushafRepository mushaf;
  final fonts = PageFontLoader();
  final glyph = GlyphExactRenderer(fonts, fallback: const FallbackRenderer());

  setUpAll(() async {
    mushaf = await AssetMushafRepository.load();
    // Loaded outside the tests' fake clock, so each page draws at once.
    for (final page in [1, 187, 582]) {
      await fonts.load(page);
    }
  });

  Future<void> pump(
    WidgetTester tester,
    int number, {
    ValueChanged<WordRef>? onWordTap,
    double width = kNarrowWidth,
    double height = _height,
  }) async {
    final page = await mushaf.page(number);
    await pumpPhone(
      tester,
      Scaffold(
        body: MushafPageView(
          page: page,
          mushaf: mushaf,
          renderer: glyph,
          onWordTap: onWordTap,
        ),
      ),
      textScale: 1,
      width: width,
      height: height,
    );
  }

  testWidgets('the header names the first surah and the page', (tester) async {
    await pump(tester, 582);
    final name = mushaf.surah(78).nameAr;
    // Once in the header and once on the surah-name line.
    expect(find.text('سورة $name'), findsNWidgets(2));
    expect(find.text('صفحة ${formatInt(582)}'), findsOneWidget);
  });

  testWidgets('page 1 has a surah-name line and no basmallah line', (
    tester,
  ) async {
    final page = await mushaf.page(1);
    expect(
      page.lines.where((l) => l.type == MushafLineType.basmallah),
      isEmpty,
    );
    await pump(tester, 1);
    expect(find.text('سورة ${mushaf.surah(1).nameAr}'), findsNWidgets(2));
    expect(find.textContaining('بِسۡمِ ٱللَّهِ'), findsNothing);
  });

  testWidgets('page 582 draws a basmallah line', (tester) async {
    await pump(tester, 582);
    expect(find.text('بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ'), findsOneWidget);
  });

  testWidgets('At-Tawbah starts without a basmallah', (tester) async {
    final page = await mushaf.page(mushaf.surah(9).startPage);
    expect(
      page.lines.any((l) => l.type == MushafLineType.surahName && l.surah == 9),
      isTrue,
    );
    expect(
      page.lines.where((l) => l.type == MushafLineType.basmallah),
      isEmpty,
    );
    await pump(tester, 187);
    expect(find.text('بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ'), findsNothing);
  });

  testWidgets('tapping a word reports its WordRef', (tester) async {
    final tapped = <WordRef>[];
    await pump(tester, 582, onWordTap: tapped.add);
    final page = await mushaf.page(582);
    final word = page.lines[4].words[1].ref;
    await tester.tap(find.byKey(ValueKey(word)));
    expect(tapped, [word]);
  });

  testWidgets('a wide, short box gets a centered page-shaped frame', (
    tester,
  ) async {
    await pump(tester, 582, width: 900, height: 360);
    final frame = find.descendant(
      of: find.byType(MushafPageView),
      matching: find.byType(AspectRatio),
    );
    final size = tester.getSize(frame);
    expect(size.width / size.height, closeTo(pageAspectRatio, 0.01));
    expect(tester.getCenter(frame).dx, closeTo(450, 0.5));
    expect(tester.takeException(), isNull);
  });
}
