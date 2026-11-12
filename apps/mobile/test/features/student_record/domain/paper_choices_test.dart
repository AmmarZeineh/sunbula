import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/student_record/domain/juz_progress.dart';
import 'package:sunbula/features/student_record/domain/paper_choices.dart';
import 'package:sunbula/features/student_record/domain/student_record.dart';

JuzProgress juz(int n, Coverage coverage, {bool fromPaper = false}) =>
    JuzProgress(
      juz: n,
      firstPage: 1,
      lastPage: 20,
      coverage: coverage,
      fullPages: coverage == Coverage.full ? 20 : 0,
      fromPaper: fromPaper,
    );

void main() {
  test('juz memorized whole or entered from paper are counted', () {
    expect(
      countedJuz([
        juz(1, Coverage.full),
        juz(2, Coverage.partial),
        juz(3, Coverage.none),
        juz(4, Coverage.full, fromPaper: true),
      ]),
      {1, 4},
    );
  });

  test('surahs memorized whole or entered from paper are counted', () {
    final progress = StudentProgress(
      memorizedWords: 0,
      totalWords: 1,
      percent: 0,
      pages: const [],
      surahs: [
        for (var n = 1; n <= 114; n++)
          n == 1
              ? Coverage.full
              : n == 2
              ? Coverage.partial
              : Coverage.none,
      ],
      appWords: 0,
      paperWords: 0,
    );

    expect(
      countedSurahs(progress, const [
        PaperPortion(PaperKind.surah, 67),
        PaperPortion(PaperKind.juz, 30),
      ]),
      {1, 67},
    );
  });

  test('a juz lists its own entry, then its surahs, saved ones only', () {
    const paper = [
      PaperPortion(PaperKind.surah, 78, entryId: 's-78'),
      PaperPortion(PaperKind.juz, 30, entryId: 'j-30'),
      PaperPortion(PaperKind.surah, 1, entryId: 's-1'),
      PaperPortion(PaperKind.surah, 80),
      PaperPortion(PaperKind.juz, 29, entryId: 'j-29'),
    ];

    expect(paperEntriesOfJuz(30, [78, 79, 80], paper).map((p) => p.entryId), [
      'j-30',
      's-78',
    ]);
  });
}
