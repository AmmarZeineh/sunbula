import 'package:flutter/widgets.dart';

import '../../domain/mistake_mark.dart';
import '../../domain/mushaf_line.dart';
import '../../domain/mushaf_page.dart';
import '../../domain/word_ref.dart';

/// Draws the lines of one mushaf page in the space it is given: the ayah
/// lines with their words, the words marked with mistakes, and a tap target
/// per word. Implementations are picked by `MushafRendererKind`.
///
/// The page font knows only the ayah lines, so a surah-name or basmallah
/// line is drawn by [otherLine], in the same line slot the printed page
/// gives it.
abstract interface class MushafPageRenderer {
  Widget build(
    BuildContext c,
    MushafPage page, {
    required Map<WordRef, MistakeMark> marks,
    ValueChanged<WordRef>? onWordTap,
    required Widget Function(MushafLine line) otherLine,
  });
}
