import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/attendance_status.dart';
import '../domain/class_session.dart';
import '../domain/recitation_grade.dart';

/// The Arabic name of an attendance status.
String attendanceLabel(AppLocalizations l10n, AttendanceStatus status) =>
    switch (status) {
      AttendanceStatus.present => l10n.attendancePresent,
      AttendanceStatus.absent => l10n.attendanceAbsent,
      AttendanceStatus.late => l10n.attendanceLate,
      AttendanceStatus.excused => l10n.attendanceExcused,
    };

/// The Arabic name of a recitation grade.
String gradeLabel(AppLocalizations l10n, RecitationGrade grade) =>
    switch (grade) {
      RecitationGrade.excellent => l10n.gradeExcellent,
      RecitationGrade.veryGood => l10n.gradeVeryGood,
      RecitationGrade.good => l10n.gradeGood,
      RecitationGrade.repeat => l10n.gradeRepeat,
    };

/// What was recited, as "surah, page n" (or "surah, page a–b" over several
/// pages), the surah being the one the recitation starts in.
String portionOf(
  AppLocalizations l10n,
  MushafRepository mushaf,
  StudentRecitation recitation,
) {
  final surah = mushaf.surah(recitation.range.from.surah).nameAr;
  final pages = recitation.pages.isEmpty
      ? [mushaf.pageOf(recitation.range.from)]
      : recitation.pages;
  if (pages.first == pages.last) {
    return l10n.classPortionPage(surah, formatInt(pages.first));
  }
  return l10n.classPortionPages(
    surah,
    formatInt(pages.first),
    formatInt(pages.last),
  );
}
