import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/mushaf/presentation/mushaf_page_view.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/fallback_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/glyph_exact_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/mushaf_page_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/page_font_loader.dart';

import '../../../helpers/golden_harness.dart';

const _goldens = '../../../goldens';
const double _viewHeight = 560;

void main() {
  late AssetMushafRepository mushaf;
  final fonts = PageFontLoader();
  final renderers = <String, MushafPageRenderer>{
    'glyph': GlyphExactRenderer(fonts, fallback: const FallbackRenderer()),
    'fallback': const FallbackRenderer(),
  };

  setUpAll(() async {
    mushaf = await AssetMushafRepository.load();
    // Loaded outside the tests' fake clock, so each page draws at once.
    for (final page in [1, 582]) {
      await fonts.load(page);
    }
  });

  for (final number in [1, 582]) {
    for (final entry in renderers.entries) {
      for (final scale in kTextScales) {
        final name =
            'mushaf_p${number.toString().padLeft(3, '0')}_${entry.key}'
            '_${scaleTag(scale)}';
        testWidgets('mushaf page $number, ${entry.key} renderer, text scale '
            '$scale', (tester) async {
          final page = await mushaf.page(number);
          final marks = number == 582
              ? {
                  page.lines[3].words[1].ref: const MistakeMark(
                    MistakeType.forgot,
                  ),
                  page.lines[6].words[0].ref: const MistakeMark(
                    MistakeType.diacritics,
                  ),
                }
              : <WordRef, MistakeMark>{};
          await pumpPhone(
            tester,
            Scaffold(
              backgroundColor: SunbulaColors.ivory,
              body: MushafPageView(
                page: page,
                mushaf: mushaf,
                renderer: entry.value,
                marks: marks,
              ),
            ),
            textScale: scale,
            height: _viewHeight,
          );
          await expectLater(
            goldenApp,
            matchesGoldenFile('$_goldens/$name.png'),
          );
        }, tags: 'golden');
      }
    }
  }
}
