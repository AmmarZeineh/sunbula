import 'ayah_ref.dart';

/// One word of an ayah, as a mistake is stored: `(surah, ayah, wordIndex)`.
///
/// [wordIndex] counts from 1; ayah-end markers are not words.
final class WordRef {
  const WordRef(this.surah, this.ayah, this.wordIndex);

  final int surah;
  final int ayah;
  final int wordIndex;

  AyahRef get ayahRef => AyahRef(surah, ayah);

  @override
  bool operator ==(Object other) =>
      other is WordRef &&
      other.surah == surah &&
      other.ayah == ayah &&
      other.wordIndex == wordIndex;

  @override
  int get hashCode => Object.hash(surah, ayah, wordIndex);

  @override
  String toString() => '$surah:$ayah:$wordIndex';
}
