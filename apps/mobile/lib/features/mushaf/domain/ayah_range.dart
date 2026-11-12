import 'ayah_ref.dart';

/// The ayahs from [from] to [to], both included, in mushaf order.
final class AyahRange {
  /// Throws an [ArgumentError] when [from] comes after [to].
  AyahRange(this.from, this.to) {
    if (to < from) {
      throw ArgumentError('$from comes after $to');
    }
  }

  final AyahRef from;
  final AyahRef to;

  bool contains(AyahRef ayah) => from <= ayah && ayah <= to;

  @override
  bool operator ==(Object other) =>
      other is AyahRange && other.from == from && other.to == to;

  @override
  int get hashCode => Object.hash(from, to);

  @override
  String toString() => '$from–$to';
}
