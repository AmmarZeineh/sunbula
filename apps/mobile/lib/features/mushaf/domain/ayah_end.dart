import 'ayah_ref.dart';

/// An ayah-end marker as printed: the ornament holding the ayah's number,
/// right after the ayah's last word, or opening the next line when the print
/// carries it over. Not a word: it is never tapped or marked.
final class AyahEnd {
  const AyahEnd(this.ayah, {required this.glyph, required this.after});

  final AyahRef ayah;

  /// Its code point in the QPC V1 font of its page.
  final String glyph;

  /// How many of its line's words come before it (0: it opens the line).
  final int after;

  @override
  String toString() => 'AyahEnd($ayah)';
}
