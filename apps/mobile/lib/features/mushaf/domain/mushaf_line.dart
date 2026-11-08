import 'mushaf_word.dart';

/// What a line of the printed page holds.
enum MushafLineType { ayah, surahName, basmallah }

/// One line of a mushaf page.
final class MushafLine {
  MushafLine({
    required this.number,
    required this.type,
    required this.centered,
    this.surah,
    List<MushafWord> words = const [],
  }) : words = List.unmodifiable(words);

  /// 1-based, top to bottom.
  final int number;
  final MushafLineType type;

  /// The line is centered rather than justified across the page.
  final bool centered;

  /// On a [MushafLineType.surahName] line, the surah it names.
  final int? surah;

  /// In reading order; empty unless [type] is [MushafLineType.ayah].
  final List<MushafWord> words;

  @override
  String toString() => 'MushafLine($number, ${type.name})';
}
