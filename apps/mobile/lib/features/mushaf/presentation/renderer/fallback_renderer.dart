import 'package:flutter/widgets.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/format/arabic_format.dart';
import '../../domain/ayah_end.dart';
import '../../domain/mistake_mark.dart';
import '../../domain/mushaf_line.dart';
import '../../domain/mushaf_page.dart';
import '../../domain/mushaf_word.dart';
import '../../domain/word_ref.dart';
import 'mushaf_line_grid.dart';
import 'mushaf_page_renderer.dart';

/// Draws each word's text in KFGQPC Uthmanic HAFS, on the printed page's
/// lines. An ayah end is its number in Eastern Arabic digits, which the
/// font itself draws inside the ayah-end ornament.
///
/// For when the page fonts are not available: every word keeps its line,
/// but the shapes and widths are the font's, not the print's.
class FallbackRenderer implements MushafPageRenderer {
  const FallbackRenderer();

  @override
  Widget build(
    BuildContext c,
    MushafPage page, {
    required Map<WordRef, MistakeMark> marks,
    Set<WordRef> previous = const {},
    ValueChanged<WordRef>? onWordTap,
    required Widget Function(MushafLine line) otherLine,
  }) => MushafLineGrid(
    key: ValueKey(('fallback', page.number)),
    page: page,
    family: SunbulaType.uthmanicHafs,
    wordText: _text,
    endText: _number,
    marks: marks,
    previous: previous,
    onWordTap: onWordTap,
    otherLine: otherLine,
  );

  static String _text(MushafWord word) => word.text;

  static String _number(AyahEnd end) => formatInt(end.ayah.ayah);
}
