import 'package:flutter/widgets.dart';

import '../../domain/mistake_mark.dart';
import '../../domain/mushaf_page.dart';
import '../../domain/word_ref.dart';

/// Draws one mushaf page: its lines, the words marked with mistakes, and a
/// tap target per word. Implementations are picked by `MushafRendererKind`.
abstract interface class MushafPageRenderer {
  Widget build(
    BuildContext c,
    MushafPage page, {
    required Map<WordRef, MistakeMark> marks,
    ValueChanged<WordRef>? onWordTap,
  });
}
