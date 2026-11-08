import 'mushaf_line.dart';

/// One page of the Madani mushaf (1 to 604).
final class MushafPage {
  MushafPage({required this.number, required List<MushafLine> lines})
    : lines = List.unmodifiable(lines);

  final int number;

  /// Top to bottom.
  final List<MushafLine> lines;

  @override
  String toString() => 'MushafPage($number)';
}
