import '../../class_session/domain/recitation_grade.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import 'juz_progress.dart';
import 'student_record.dart';

/// How far a surah is memorized, as the juz detail lists it.
enum SurahStatus {
  /// Memorized completely.
  full,

  /// Not complete, and the newest loaded recitation that touches it was
  /// graded "repeat".
  repeat,

  /// Memorized in part.
  partial,

  /// Nothing memorized.
  none,
}

/// One surah of a juz with its [status].
final class SurahProgress {
  const SurahProgress({
    required this.surah,
    required this.status,
    required this.fromPaper,
  });

  /// 1 to 114.
  final int surah;
  final SurahStatus status;

  /// Entered whole from the paper sheet.
  final bool fromPaper;
}

/// The surahs of [juz] with their status.
///
/// A surah that is not complete is "repeat" when the newest recitation among
/// [recitations] (newest first) whose range touches it was graded repeat.
List<SurahProgress> juzSurahs({
  required JuzProgress juz,
  required StudentProgress progress,
  required List<PaperPortion> paper,
  required List<RecordedRecitation> recitations,
  required MushafRepository mushaf,
}) {
  final paperSurahs = {
    for (final p in paper)
      if (p.kind == PaperKind.surah) p.number,
  };
  return [
    for (final surah in juz.surahs(mushaf))
      SurahProgress(
        surah: surah,
        status: _statusOf(
          progress.surahs[surah - 1],
          _newestTouching(recitations, surah),
        ),
        fromPaper: paperSurahs.contains(surah),
      ),
  ];
}

RecordedRecitation? _newestTouching(
  List<RecordedRecitation> recitations,
  int surah,
) {
  for (final r in recitations) {
    if (r.range.from.surah <= surah && surah <= r.range.to.surah) {
      return r;
    }
  }
  return null;
}

SurahStatus _statusOf(Coverage coverage, RecordedRecitation? newest) {
  if (coverage == Coverage.full) {
    return SurahStatus.full;
  }
  if (newest?.grade == RecitationGrade.repeat) {
    return SurahStatus.repeat;
  }
  return coverage == Coverage.partial ? SurahStatus.partial : SurahStatus.none;
}
