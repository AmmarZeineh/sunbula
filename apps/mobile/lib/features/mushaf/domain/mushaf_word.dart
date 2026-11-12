import 'word_ref.dart';

/// A word as printed on its page line.
final class MushafWord {
  const MushafWord(this.ref, {required this.glyph, required this.text});

  final WordRef ref;

  /// The word's code point in the QPC V1 font of its page.
  final String glyph;

  /// The word in KFGQPC Hafs Unicode, for the fallback renderer.
  final String text;

  @override
  String toString() => 'MushafWord($ref)';
}
