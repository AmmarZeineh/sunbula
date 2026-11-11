import '../../mushaf/domain/mushaf_repository.dart';
import 'student_record.dart';

/// One juz of a student's memorization, for the thirty arches.
final class JuzProgress {
  const JuzProgress({
    required this.juz,
    required this.firstPage,
    required this.lastPage,
    required this.coverage,
    required this.fullPages,
    required this.fromPaper,
  });

  /// 1 to 30.
  final int juz;

  /// The pages it is printed on, first to last.
  final int firstPage;
  final int lastPage;

  final Coverage coverage;

  /// Its pages memorized completely.
  final int fullPages;

  /// Entered whole from the paper sheet (a juz portion), shown striped.
  final bool fromPaper;

  int get pageCount => lastPage - firstPage + 1;

  /// The surahs with at least one ayah in this juz, in order.
  List<int> surahs(MushafRepository mushaf) {
    final first = mushaf.ayahsOnPage(firstPage).first.surah;
    final last = mushaf.ayahsOnPage(lastPage).last.surah;
    return [for (var s = first; s <= last; s++) s];
  }
}

/// The thirty juz of [progress], by their pages.
///
/// A juz runs from the page it starts on to the page before the next one
/// starts. Four juz (4, 7, 11, 26) start part way down a page; that page
/// counts toward the juz starting on it, as the printed Madani mushaf marks
/// it, so the arches show the printed juz. A juz is full when all its pages
/// are, untouched when none is.
List<JuzProgress> juzProgress(
  StudentProgress progress,
  List<PaperPortion> paper,
  MushafRepository mushaf,
) {
  final paperJuz = {
    for (final p in paper)
      if (p.kind == PaperKind.juz) p.number,
  };
  final starts = [
    for (var n = 1; n <= 30; n++) mushaf.pageOf(mushaf.juzStart(n)),
    progress.pages.length + 1,
  ];
  return [
    for (var n = 1; n <= 30; n++)
      _juz(n, starts[n - 1], starts[n] - 1, progress, paperJuz.contains(n)),
  ];
}

JuzProgress _juz(
  int juz,
  int firstPage,
  int lastPage,
  StudentProgress progress,
  bool fromPaper,
) {
  final pages = progress.pages.sublist(firstPage - 1, lastPage);
  final full = pages.where((p) => p == Coverage.full).length;
  return JuzProgress(
    juz: juz,
    firstPage: firstPage,
    lastPage: lastPage,
    coverage: full == pages.length
        ? Coverage.full
        : pages.every((p) => p == Coverage.none)
        ? Coverage.none
        : Coverage.partial,
    fullPages: full,
    fromPaper: fromPaper,
  );
}
