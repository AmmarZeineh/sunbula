import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/ayah_end.dart';
import '../domain/ayah_range.dart';
import '../domain/ayah_ref.dart';
import '../domain/mushaf_line.dart';
import '../domain/mushaf_page.dart';
import '../domain/mushaf_repository.dart';
import '../domain/mushaf_word.dart';
import '../domain/surah.dart';
import '../domain/word_ref.dart';

/// [MushafRepository] over the bundled `mushaf-pages-v1.json`, the verified
/// export of `packages/quran-data` (copied by `tool/sync_mushaf.sh`).
///
/// The file is parsed once, off the UI isolate, and kept in memory.
final class AssetMushafRepository implements MushafRepository {
  AssetMushafRepository._(this._data);

  static const String assetPath = 'assets/mushaf/mushaf-pages-v1.json';

  /// Reads and parses the asset. Throws a [FormatException] when it is not
  /// the full 604-page Madani mushaf.
  static Future<AssetMushafRepository> load({AssetBundle? bundle}) async {
    final json = await (bundle ?? rootBundle).loadString(
      assetPath,
      cache: false,
    );
    return AssetMushafRepository._(await compute(_parse, json));
  }

  final _MushafData _data;

  @override
  Future<MushafPage> page(int number) async => _data.pages[_pageIndex(number)];

  @override
  int pageOf(AyahRef a) =>
      _data.pageOfAyah[a] ??
      (throw ArgumentError.value(a, 'a', 'No such ayah'));

  @override
  List<AyahRef> ayahsOnPage(int page) => _data.ayahsByPage[_pageIndex(page)];

  @override
  Surah surah(int n) {
    RangeError.checkValueInInterval(n, 1, _data.surahs.length, 'n');
    return _data.surahs[n - 1];
  }

  @override
  AyahRange rangeOfPages(int from, int to) {
    _pageIndex(from);
    _pageIndex(to);
    if (from > to) {
      throw ArgumentError('Page $from comes after page $to');
    }
    return AyahRange(ayahsOnPage(from).first, ayahsOnPage(to).last);
  }

  @override
  int juzOf(AyahRef a) {
    pageOf(a);
    final starts = _data.juzStarts;
    var juz = 1;
    while (juz < starts.length && starts[juz] <= a) {
      juz++;
    }
    return juz;
  }

  @override
  AyahRef juzStart(int n) {
    RangeError.checkValueInInterval(n, 1, _data.juzStarts.length, 'n');
    return _data.juzStarts[n - 1];
  }

  int _pageIndex(int number) {
    RangeError.checkValueInInterval(number, 1, _data.pages.length, 'page');
    return number - 1;
  }
}

final class _MushafData {
  const _MushafData(
    this.pages,
    this.surahs,
    this.pageOfAyah,
    this.ayahsByPage,
    this.juzStarts,
  );

  final List<MushafPage> pages;
  final List<Surah> surahs;
  final Map<AyahRef, int> pageOfAyah;

  /// Index 0 is page 1.
  final List<List<AyahRef>> ayahsByPage;

  /// Index 0 is juz 1.
  final List<AyahRef> juzStarts;
}

const int _pageCount = 604;
const int _surahCount = 114;
const int _ayahCount = 6236;
const int _juzCount = 30;

const Map<String, MushafLineType> _lineTypes = {
  'ayah': MushafLineType.ayah,
  'surah_name': MushafLineType.surahName,
  'basmallah': MushafLineType.basmallah,
};

/// Runs in a background isolate (see [compute]).
_MushafData _parse(String json) {
  final root = jsonDecode(json) as Map<String, dynamic>;
  if (root['version'] != 'madani-hafs-v1') {
    throw FormatException('Unknown mushaf version', root['version']);
  }

  final surahs = [
    for (final s
        in (root['surahs'] as List<dynamic>).cast<Map<String, dynamic>>())
      Surah(
        s['number'] as int,
        s['nameAr'] as String,
        s['ayahCount'] as int,
        s['startPage'] as int,
      ),
  ];
  final juzStarts = [
    for (final (i, j)
        in (root['juz'] as List<dynamic>).cast<Map<String, dynamic>>().indexed)
      if (j['juz'] == i + 1)
        AyahRef(j['surah'] as int, j['ayah'] as int)
      else
        throw FormatException('Juz out of order', j),
  ];
  final pageOfAyah = {
    for (final a
        in (root['ayahs'] as List<dynamic>).cast<Map<String, dynamic>>())
      AyahRef(a['surah'] as int, a['ayah'] as int): a['page'] as int,
  };

  final pages = <MushafPage>[];
  final ayahsByPage = <List<AyahRef>>[];
  for (final p
      in (root['pages'] as List<dynamic>).cast<Map<String, dynamic>>()) {
    final ayahs = <AyahRef>[];
    final lines = [
      for (final l
          in (p['lines'] as List<dynamic>).cast<Map<String, dynamic>>())
        MushafLine(
          number: l['line'] as int,
          type:
              _lineTypes[l['type']] ??
              (throw FormatException('Unknown line type', l['type'])),
          centered: l['centered'] as bool,
          surah: l['surah'] as int?,
          words: [
            for (final w in (l['words'] as List<dynamic>).cast<List<dynamic>>())
              _word(w, ayahs),
          ],
          ayahEnds: [
            for (final e
                in ((l['ends'] as List<dynamic>?) ?? const [])
                    .cast<List<dynamic>>())
              _ayahEnd(e),
          ],
        ),
    ];
    pages.add(MushafPage(number: p['page'] as int, lines: lines));
    ayahsByPage.add(List.unmodifiable(ayahs));
  }

  if (pages.length != _pageCount ||
      surahs.length != _surahCount ||
      pageOfAyah.length != _ayahCount ||
      juzStarts.length != _juzCount) {
    throw FormatException(
      'Expected $_pageCount pages, $_surahCount surahs, $_ayahCount ayahs '
      'and $_juzCount juz; got ${pages.length}, ${surahs.length}, '
      '${pageOfAyah.length} and ${juzStarts.length}',
    );
  }
  return _MushafData(
    List.unmodifiable(pages),
    List.unmodifiable(surahs),
    Map.unmodifiable(pageOfAyah),
    List.unmodifiable(ayahsByPage),
    List.unmodifiable(juzStarts),
  );
}

/// `[surah, ayah, wordIndex, glyph, text]`; adds a new ayah to [ayahs].
MushafWord _word(List<dynamic> w, List<AyahRef> ayahs) {
  final ref = WordRef(w[0] as int, w[1] as int, w[2] as int);
  final ayah = ref.ayahRef;
  if (ayahs.isEmpty || ayahs.last != ayah) {
    ayahs.add(ayah);
  }
  return MushafWord(ref, glyph: w[3] as String, text: w[4] as String);
}

/// `[surah, ayah, glyph, after]`.
AyahEnd _ayahEnd(List<dynamic> e) => AyahEnd(
  AyahRef(e[0] as int, e[1] as int),
  glyph: e[2] as String,
  after: e[3] as int,
);
