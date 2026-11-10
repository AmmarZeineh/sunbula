import 'fallback_renderer.dart';
import 'glyph_exact_renderer.dart';
import 'mushaf_page_renderer.dart';
import 'page_font_loader.dart';
import 'renderer_config.dart';

/// The renderer of [kind]. The glyph-exact one loads page fonts with
/// [fonts] and falls back to Uthmanic HAFS for a page whose font fails.
MushafPageRenderer mushafRendererFor(
  MushafRendererKind kind, {
  required PageFontLoader fonts,
}) => switch (kind) {
  MushafRendererKind.glyphExact => GlyphExactRenderer(
    fonts,
    fallback: const FallbackRenderer(),
  ),
  MushafRendererKind.fallback => const FallbackRenderer(),
};
