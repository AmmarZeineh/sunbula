import 'ayah_range.dart';
import 'ayah_ref.dart';
import 'mushaf_page.dart';
import 'surah.dart';

/// The bundled Madani mushaf (Hafs, 604 pages), read-only.
///
/// Pages are 1 to 604 and surahs 1 to 114; other numbers throw a
/// [RangeError], and an ayah that does not exist throws an [ArgumentError].
abstract interface class MushafRepository {
  Future<MushafPage> page(int number);

  /// The page the ayah is printed on (every ayah sits on one page).
  int pageOf(AyahRef a);

  /// The ayahs printed on [page], in mushaf order.
  List<AyahRef> ayahsOnPage(int page);

  Surah surah(int n);

  /// From the first ayah of page [from] to the last ayah of page [to].
  AyahRange rangeOfPages(int from, int to);

  /// The juz (1 to 30) [a] is in.
  int juzOf(AyahRef a);

  /// The first ayah of juz [n] (1 to 30).
  AyahRef juzStart(int n);
}
