import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/student_record/domain/juz_progress.dart';
import 'package:sunbula/features/student_record/domain/student_record.dart';

StudentProgress progressOf(Coverage Function(int page) page) => StudentProgress(
  memorizedWords: 0,
  totalWords: 0,
  percent: 0,
  pages: [for (var p = 1; p <= 604; p++) page(p)],
  surahs: List.filled(114, Coverage.none),
  appWords: 0,
  paperWords: 0,
);

void main() {
  late AssetMushafRepository mushaf;

  setUpAll(() async => mushaf = await AssetMushafRepository.load());

  test('each juz starts on its printed page', () {
    final juz = juzProgress(progressOf((_) => Coverage.none), const [], mushaf);

    expect(juz.map((j) => j.firstPage), [
      1, 22, 42, 62, 82, 102, 121, 142, 162, 182, //
      201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
      402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
    ]);
  });

  test('the thirty juz cover the 604 pages', () {
    final juz = juzProgress(progressOf((_) => Coverage.none), const [], mushaf);

    expect(juz, hasLength(30));
    expect((juz.first.firstPage, juz.first.lastPage), (1, 21));
    expect((juz.last.firstPage, juz.last.lastPage), (582, 604));
    expect(juz.fold<int>(0, (sum, j) => sum + j.pageCount), 604);
    expect(juz.last.surahs(mushaf).first, 78);
    expect(juz.last.surahs(mushaf).last, 114);
  });

  test('full, partial and untouched juz', () {
    // Juz 30 and 29 whole, and a page and a half of juz 28.
    final juz = juzProgress(
      progressOf(
        (p) => p >= 562
            ? Coverage.full
            : p == 561
            ? Coverage.partial
            : Coverage.none,
      ),
      const [PaperPortion(PaperKind.juz, 30), PaperPortion(PaperKind.surah, 1)],
      mushaf,
    );

    expect(juz[29].coverage, Coverage.full);
    expect(juz[29].fromPaper, isTrue);
    expect(juz[28].coverage, Coverage.full);
    expect(juz[28].fromPaper, isFalse);
    expect(juz[27].coverage, Coverage.partial);
    expect(juz[27].fullPages, 0);
    expect(juz[0].coverage, Coverage.none);
    expect(juz[0].fromPaper, isFalse, reason: 'a surah portion is not a juz');
  });
}
