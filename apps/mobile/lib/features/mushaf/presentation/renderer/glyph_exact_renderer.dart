import 'package:flutter/widgets.dart';

import '../../domain/ayah_end.dart';
import '../../domain/mistake_mark.dart';
import '../../domain/mushaf_line.dart';
import '../../domain/mushaf_page.dart';
import '../../domain/mushaf_word.dart';
import '../../domain/word_ref.dart';
import 'mushaf_line_grid.dart';
import 'mushaf_page_renderer.dart';
import 'page_font_loader.dart';

/// Draws a page as printed: each word, and each ayah end, is one glyph of
/// the page's own QPC V1 font, on the page's lines.
///
/// The font loads on demand (the pages either side start loading too); the
/// page stays blank until it is ready, and a font that cannot load is
/// reported and the page drawn by [_fallback] instead, so the class goes on.
class GlyphExactRenderer implements MushafPageRenderer {
  const GlyphExactRenderer(this._fonts, {required this._fallback});

  final PageFontLoader _fonts;
  final MushafPageRenderer _fallback;

  @override
  Widget build(
    BuildContext c,
    MushafPage page, {
    required Map<WordRef, MistakeMark> marks,
    Set<WordRef> previous = const {},
    ValueChanged<WordRef>? onWordTap,
    required Widget Function(MushafLine line) otherLine,
  }) => _GlyphPage(
    key: ValueKey(('glyph', page.number)),
    fonts: _fonts,
    page: page,
    marks: marks,
    previous: previous,
    onWordTap: onWordTap,
    otherLine: otherLine,
    fallback: _fallback,
  );
}

class _GlyphPage extends StatefulWidget {
  const _GlyphPage({
    super.key,
    required this.fonts,
    required this.page,
    required this.marks,
    required this.previous,
    required this.onWordTap,
    required this.otherLine,
    required this.fallback,
  });

  final PageFontLoader fonts;
  final MushafPage page;
  final Map<WordRef, MistakeMark> marks;
  final Set<WordRef> previous;
  final ValueChanged<WordRef>? onWordTap;
  final Widget Function(MushafLine line) otherLine;
  final MushafPageRenderer fallback;

  @override
  State<_GlyphPage> createState() => _GlyphPageState();
}

enum _Font { loading, ready, failed }

class _GlyphPageState extends State<_GlyphPage> {
  late _Font _font;

  @override
  void initState() {
    super.initState();
    final number = widget.page.number;
    final fonts = widget.fonts;
    if (fonts.isLoaded(number)) {
      _font = _Font.ready;
      fonts.preloadAround(number);
      return;
    }
    _font = _Font.loading;
    // This page's font is asked for first, so its load is not queued
    // behind the pages either side.
    final load = fonts.load(number);
    fonts.preloadAround(number);
    load.then(
      (_) {
        if (mounted) {
          setState(() => _font = _Font.ready);
        }
      },
      onError: (Object error, StackTrace stack) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'mushaf',
            context: ErrorDescription('while loading the font of page $number'),
          ),
        );
        if (mounted) {
          setState(() => _font = _Font.failed);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) => switch (_font) {
    _Font.loading => const SizedBox.expand(),
    _Font.ready => MushafLineGrid(
      page: widget.page,
      family: PageFontLoader.familyOf(widget.page.number),
      wordText: _glyph,
      endText: _endGlyph,
      marks: widget.marks,
      previous: widget.previous,
      onWordTap: widget.onWordTap,
      otherLine: widget.otherLine,
    ),
    _Font.failed => widget.fallback.build(
      context,
      widget.page,
      marks: widget.marks,
      previous: widget.previous,
      onWordTap: widget.onWordTap,
      otherLine: widget.otherLine,
    ),
  };

  static String _glyph(MushafWord word) => word.glyph;

  static String _endGlyph(AyahEnd end) => end.glyph;
}
