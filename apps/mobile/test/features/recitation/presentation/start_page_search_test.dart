import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/surah.dart';
import 'package:sunbula/features/recitation/presentation/start_page_search.dart';

void main() {
  late List<Surah> surahs;
  setUpAll(() async {
    final mushaf = await AssetMushafRepository.load();
    surahs = [for (var n = 1; n <= 114; n++) mushaf.surah(n)];
  });

  List<int> numbers(String query) => [
    for (final s in matchSurahs(surahs, query)) s.number,
  ];

  group('normalizeArabic', () {
    test('drops diacritics, Quranic marks and tatweel', () {
      expect(normalizeArabic('ٱلنَّبَإِ'), 'النبا');
      expect(normalizeArabic('كـتاب'), 'كتاب');
    });

    test('folds the hamza and alif forms, ة, ى, ؤ and ئ', () {
      expect(normalizeArabic('أإآٱ'), 'اااا');
      expect(normalizeArabic('البقرة'), 'البقره');
      expect(normalizeArabic('الضحى'), 'الضحي');
      expect(normalizeArabic('مؤمن'), 'مومن');
      expect(normalizeArabic('شئ'), 'شي');
    });
  });

  group('pageNumberOf', () {
    test('reads Latin, Eastern and Persian digits', () {
      expect(pageNumberOf('582'), 582);
      expect(pageNumberOf('٥٨٢'), 582);
      expect(pageNumberOf('۵۸۲'), 582);
      expect(pageNumberOf(' 7 '), 7);
    });

    test('only 1 to 604', () {
      expect(pageNumberOf('0'), isNull);
      expect(pageNumberOf('605'), isNull);
      expect(pageNumberOf('604'), 604);
      expect(pageNumberOf('1'), 1);
    });

    test('anything but digits is not a page', () {
      expect(pageNumberOf(''), isNull);
      expect(pageNumberOf('58a'), isNull);
      expect(pageNumberOf('النبأ'), isNull);
    });
  });

  group('matchSurahs', () {
    test('a blank query lists all 114', () {
      expect(matchSurahs(surahs, ''), hasLength(114));
      expect(matchSurahs(surahs, '   '), hasLength(114));
    });

    test('by name, with or without hamza and diacritics', () {
      expect(numbers('النبأ'), [78]);
      expect(numbers('النبا'), [78]);
      expect(numbers('النَّبَإِ'), [78]);
      expect(numbers('نبا'), [78]);
    });

    test('part of a name, ة as ه, and a leading "سورة"', () {
      expect(numbers('البقره'), [2]);
      expect(numbers('سورة البقرة'), [2]);
      expect(numbers('سورة'), hasLength(114));
    });

    test('nothing matches nonsense', () {
      expect(numbers('zzz'), isEmpty);
    });
  });
}
