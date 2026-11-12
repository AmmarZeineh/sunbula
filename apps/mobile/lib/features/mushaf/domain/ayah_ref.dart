/// One ayah of the mushaf, such as 78:1.
final class AyahRef implements Comparable<AyahRef> {
  const AyahRef(this.surah, this.ayah);

  final int surah;
  final int ayah;

  /// Mushaf order: by surah, then ayah.
  @override
  int compareTo(AyahRef other) => surah != other.surah
      ? surah.compareTo(other.surah)
      : ayah.compareTo(other.ayah);

  bool operator <(AyahRef other) => compareTo(other) < 0;

  bool operator <=(AyahRef other) => compareTo(other) <= 0;

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);

  @override
  String toString() => '$surah:$ayah';
}
