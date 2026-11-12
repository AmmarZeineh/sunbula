import 'juz_progress.dart';
import 'student_record.dart';

/// The juz that cannot be added from the paper sheet: memorized whole
/// already, from recitations or from paper (m-record.html shows them dark).
Set<int> countedJuz(List<JuzProgress> juz) => {
  for (final j in juz)
    if (j.fromPaper || j.coverage == Coverage.full) j.juz,
};

/// The surahs (1 to 114) that cannot be added from the paper sheet:
/// memorized whole already, or entered from paper as a surah.
Set<int> countedSurahs(StudentProgress progress, List<PaperPortion> paper) => {
  for (final (i, coverage) in progress.surahs.indexed)
    if (coverage == Coverage.full) i + 1,
  for (final p in paper)
    if (p.kind == PaperKind.surah) p.number,
};

/// The paper entries that touch juz [juz]: the juz itself, and the surahs
/// with an ayah in it ([surahsOfJuz]), in that order. Only entries the
/// server has saved (with an id) can be withdrawn, so others are left out.
List<PaperPortion> paperEntriesOfJuz(
  int juz,
  Iterable<int> surahsOfJuz,
  List<PaperPortion> paper,
) {
  final surahs = surahsOfJuz.toSet();
  return [
    for (final p in paper)
      if (p.entryId != null && p.kind == PaperKind.juz && p.number == juz) p,
    for (final p in paper)
      if (p.entryId != null &&
          p.kind == PaperKind.surah &&
          surahs.contains(p.number))
        p,
  ];
}
