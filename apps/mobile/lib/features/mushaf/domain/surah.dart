/// A surah of the mushaf.
final class Surah {
  const Surah(this.number, this.nameAr, this.ayahCount, this.startPage);

  /// 1 to 114.
  final int number;
  final String nameAr;
  final int ayahCount;

  /// The page of ayah 1. In this print the surah's name line may close the
  /// page before it (e.g. Abasa, 80).
  final int startPage;

  @override
  bool operator ==(Object other) =>
      other is Surah &&
      other.number == number &&
      other.nameAr == nameAr &&
      other.ayahCount == ayahCount &&
      other.startPage == startPage;

  @override
  int get hashCode => Object.hash(number, nameAr, ayahCount, startPage);

  @override
  String toString() => 'Surah($number, $nameAr)';
}
