import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/student_record/domain/juz_progress.dart';
import 'package:sunbula/features/student_record/domain/juz_summary.dart';
import 'package:sunbula/features/student_record/domain/student_record.dart';
import 'package:sunbula/features/student_record/domain/surah_status.dart';

import '../presentation/student_record_fakes.dart';

void main() {
  late AssetMushafRepository mushaf;
  setUpAll(() async => mushaf = await loadMushaf());

  test('the summary counts whole juz and lists the partial ones', () {
    final juz = juzProgress(omarProgress(), const [], mushaf);

    final summary = juzSummary(juz);

    expect(summary.full, 2);
    expect(summary.partial, [28]);
    expect(summary.isEmpty, isFalse);
  });

  test('a student with nothing memorized has an empty summary', () {
    final progress = StudentProgress(
      memorizedWords: 0,
      totalWords: 77430,
      percent: 0,
      pages: List.filled(604, Coverage.none),
      surahs: List.filled(114, Coverage.none),
      appWords: 0,
      paperWords: 0,
    );

    expect(juzSummary(juzProgress(progress, const [], mushaf)).isEmpty, isTrue);
  });

  group('juz 28', () {
    JuzProgress juz28() => juzProgress(omarProgress(), const [], mushaf)[27];

    List<SurahProgress> surahs(
      List<RecordedRecitation> recitations, {
      List<PaperPortion> paper = const [],
    }) => juzSurahs(
      juz: juz28(),
      progress: omarProgress(),
      paper: paper,
      recitations: recitations,
      mushaf: mushaf,
    );

    RecordedRecitation graded(int surah, RecitationGrade grade, int day) =>
        recitationOf(
          id: 'r-$surah-$day',
          range: AyahRange(AyahRef(surah, 1), AyahRef(surah, 6)),
          grade: grade,
          at: DateTime.utc(2026, 11, day, 7),
        );

    test('lists the surahs of the juz in order', () {
      expect(surahs(const []).map((s) => s.surah), [
        58,
        59,
        60,
        61,
        62,
        63,
        64,
        65,
        66,
      ]);
    });

    test('whole, partly and not memorized', () {
      final status = {for (final s in surahs(const [])) s.surah: s.status};

      expect(status[59], SurahStatus.full);
      expect(status[60], SurahStatus.full);
      expect(status[58], SurahStatus.partial);
      expect(status[61], SurahStatus.partial);
      expect(status[62], SurahStatus.none);
    });

    test('a surah that is not whole is "repeat" when the newest recitation '
        'touching it was graded repeat', () {
      final status = {
        for (final s in surahs([
          graded(58, RecitationGrade.repeat, 7),
          graded(61, RecitationGrade.good, 6),
        ]))
          s.surah: s.status,
      };

      expect(status[58], SurahStatus.repeat);
      expect(status[61], SurahStatus.partial);
    });

    test('only the newest recitation counts, and a whole surah is never '
        'repeat', () {
      final status = {
        for (final s in surahs([
          graded(58, RecitationGrade.excellent, 8),
          graded(58, RecitationGrade.repeat, 7),
          graded(59, RecitationGrade.repeat, 7),
        ]))
          s.surah: s.status,
      };

      expect(status[58], SurahStatus.partial);
      expect(status[59], SurahStatus.full);
    });

    test('a range crossing surahs touches each of them', () {
      final crossing = recitationOf(
        range: AyahRange(const AyahRef(60, 1), const AyahRef(62, 3)),
        grade: RecitationGrade.repeat,
      );

      final status = {
        for (final s in surahs([crossing])) s.surah: s.status,
      };

      expect(status[61], SurahStatus.repeat);
      expect(status[62], SurahStatus.repeat);
      expect(status[63], SurahStatus.none);
    });

    test('a surah entered from the paper sheet is marked', () {
      final marked = {
        for (final s in surahs(
          const [],
          paper: const [
            PaperPortion(PaperKind.surah, 61),
            PaperPortion(PaperKind.juz, 30),
          ],
        ))
          s.surah: s.fromPaper,
      };

      expect(marked[61], isTrue);
      expect(marked[60], isFalse);
    });
  });
}
