import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_line.dart';
import 'package:sunbula/features/mushaf/domain/surah.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';

const String _asset = 'assets/mushaf/mushaf-pages-v1.json';

/// The verified export the asset is copied from (tool/sync_mushaf.sh).
const String _export =
    '../../packages/quran-data/dist/mushaf-pages-v1.json.sha256';

void main() {
  group('bundled asset', () {
    test('asset sha256 matches', () {
      final digest = sha256.convert(File(_asset).readAsBytesSync());
      final line = '$digest  mushaf-pages-v1.json\n';

      expect(File('$_asset.sha256').readAsStringSync(), line);
      expect(
        File(_export).readAsStringSync(),
        line,
        reason: 'run tool/sync_mushaf.sh after `export:mobile`',
      );
    });
  });

  group('AssetMushafRepository', () {
    late AssetMushafRepository repository;

    setUpAll(() async {
      repository = await AssetMushafRepository.load();
    });

    test('knows the juz of every ayah, 30 of them', () {
      expect(repository.juzStart(1), const AyahRef(1, 1));
      expect(repository.juzStart(2), const AyahRef(2, 142));
      expect(repository.juzStart(30), const AyahRef(78, 1));
      expect(repository.juzOf(const AyahRef(1, 1)), 1);
      expect(repository.juzOf(const AyahRef(2, 141)), 1);
      expect(repository.juzOf(const AyahRef(2, 142)), 2);
      expect(repository.juzOf(const AyahRef(77, 50)), 29);
      expect(repository.juzOf(const AyahRef(78, 1)), 30);
      expect(repository.juzOf(const AyahRef(114, 6)), 30);
      for (var n = 1; n <= 30; n++) {
        expect(repository.juzOf(repository.juzStart(n)), n);
      }
      expect(() => repository.juzStart(0), throwsRangeError);
      expect(() => repository.juzStart(31), throwsRangeError);
      expect(() => repository.juzOf(const AyahRef(1, 8)), throwsArgumentError);
    });

    test('page 1 has 8 lines with a surah_name first', () async {
      final page = await repository.page(1);

      expect(page.number, 1);
      expect(page.lines, hasLength(8));
      expect(page.lines.first.type, MushafLineType.surahName);
      expect(page.lines.first.surah, 1);
      expect(page.lines.first.words, isEmpty);
      expect([for (final l in page.lines) l.number], [1, 2, 3, 4, 5, 6, 7, 8]);
    });

    test('words carry their reference, glyph and text in line order', () async {
      final line = (await repository.page(1)).lines[1];

      expect(line.type, MushafLineType.ayah);
      expect(line.words.first.ref, const WordRef(1, 1, 1));
      expect(line.words.first.glyph, isNotEmpty);
      expect(line.words.first.text, isNotEmpty);
      expect(
        [for (final w in line.words) w.ref.wordIndex],
        [for (var i = 1; i <= line.words.length; i++) i],
      );
    });

    test('page 2 opens with Al-Baqarah: name line, then basmallah', () async {
      final lines = (await repository.page(2)).lines;

      expect(lines[0].type, MushafLineType.surahName);
      expect(lines[0].surah, 2);
      expect(lines[1].type, MushafLineType.basmallah);
    });

    test('every page has its lines and 77432 words in all', () async {
      var words = 0;
      for (var n = 1; n <= 604; n++) {
        final page = await repository.page(n);
        expect(page.lines, isNotEmpty, reason: 'page $n');
        words += page.lines.fold(0, (sum, l) => sum + l.words.length);
      }
      expect(words, 77432);
    });

    test('each ayah ends with its marker, after its last word or opening '
        'the next line', () async {
      final first = (await repository.page(1)).lines[1];
      expect(first.ayahEnds, hasLength(1));
      expect(first.ayahEnds.single.ayah, const AyahRef(1, 1));
      expect(first.ayahEnds.single.glyph, '\u{FB55}');
      expect(first.ayahEnds.single.after, first.words.length);

      var ends = 0;
      var opening = 0;
      for (var n = 1; n <= 604; n++) {
        for (final line in (await repository.page(n)).lines) {
          for (final end in line.ayahEnds) {
            ends++;
            if (end.after == 0) {
              opening++;
            }
            expect(end.after, inInclusiveRange(0, line.words.length));
          }
        }
      }
      expect(ends, 6236);
      expect(opening, 566);
    });

    test('pageOf(2:1) == 2', () {
      expect(repository.pageOf(const AyahRef(2, 1)), 2);
    });

    test('pageOf(114:1) == 604', () {
      expect(repository.pageOf(const AyahRef(114, 1)), 604);
    });

    test('ayahsOnPage(582) starts at 78:1', () {
      final ayahs = repository.ayahsOnPage(582);

      expect(ayahs.first, const AyahRef(78, 1));
      expect(ayahs, orderedEquals([...ayahs]..sort()));
    });

    test('ayahsOnPage lists every ayah once, on the page pageOf gives', () {
      expect(repository.ayahsOnPage(1), [
        for (var a = 1; a <= 7; a++) AyahRef(1, a),
      ]);
      expect(repository.ayahsOnPage(3).first, const AyahRef(2, 6));

      final all = [
        for (var page = 1; page <= 604; page++)
          for (final ayah in repository.ayahsOnPage(page)) (ayah, page),
      ];
      expect(all, hasLength(6236));
      for (final (ayah, page) in all) {
        expect(repository.pageOf(ayah), page, reason: '$ayah');
      }
    });

    test('surah(n) gives its name, ayah count and start page', () {
      expect(repository.surah(78), const Surah(78, 'النبإ', 40, 582));
      expect(repository.surah(1).startPage, 1);
    });

    test(
      'a surah whose name line ends the page before starts on ayah 1',
      () async {
        // Abasa's name line is the last line of page 584.
        expect(repository.surah(80).startPage, 585);
        expect((await repository.page(584)).lines.last.surah, 80);
      },
    );

    test('rangeOfPages covers every ayah with a word on those pages', () {
      expect(
        repository.rangeOfPages(1, 1),
        AyahRange(const AyahRef(1, 1), const AyahRef(1, 7)),
      );
      expect(
        repository.rangeOfPages(582, 604),
        AyahRange(const AyahRef(78, 1), const AyahRef(114, 6)),
      );
      expect(repository.rangeOfPages(3, 3).from, const AyahRef(2, 6));
    });

    test('rejects pages, ayahs and surahs that do not exist', () async {
      await expectLater(repository.page(0), throwsRangeError);
      await expectLater(repository.page(605), throwsRangeError);
      expect(() => repository.ayahsOnPage(605), throwsRangeError);
      expect(() => repository.rangeOfPages(3, 2), throwsArgumentError);
      expect(() => repository.surah(115), throwsRangeError);
      expect(() => repository.pageOf(const AyahRef(1, 8)), throwsArgumentError);
    });
  });
}
