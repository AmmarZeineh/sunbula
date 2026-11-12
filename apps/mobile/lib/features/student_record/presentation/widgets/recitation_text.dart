import '../../../../core/domain/local_date.dart';
import '../../../../core/format/arabic_format.dart';
import '../../../../core/time/damascus_clock.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../mushaf/domain/ayah_range.dart';
import '../../../mushaf/domain/mushaf_repository.dart';
import '../../domain/student_record.dart';

/// The Damascus day [recitation] was recorded on.
LocalDate recordedOn(RecordedRecitation recitation) =>
    DamascusClock().dateOf(recitation.recordedAt);

/// What was recited, such as "النبإ ١ إلى ٤٠".
String rangeLine(
  AppLocalizations l10n,
  MushafRepository mushaf,
  AyahRange range,
) {
  final from = range.from;
  final to = range.to;
  final fromSurah = mushaf.surah(from.surah).nameAr;
  if (from.surah == to.surah) {
    return from.ayah == to.ayah
        ? l10n.recordRangeOneAyah(fromSurah, formatInt(from.ayah))
        : l10n.recordRangeSameSurah(
            fromSurah,
            formatInt(from.ayah),
            formatInt(to.ayah),
          );
  }
  return l10n.recordRangeCrossSurah(
    fromSurah,
    formatInt(from.ayah),
    mushaf.surah(to.surah).nameAr,
    formatInt(to.ayah),
  );
}

/// "صفحتان" or "٣ صفحات" for the pages [recitation] covers.
String pagesPhrase(AppLocalizations l10n, RecordedRecitation recitation) {
  final count = recitation.pages.isEmpty ? 1 : recitation.pages.length;
  return l10n.recordPagesCount(count, formatInt(count));
}

/// "٣ أخطاء" for the mistakes of [recitation].
String mistakesPhrase(AppLocalizations l10n, RecordedRecitation recitation) {
  final count = recitation.mistakes.length;
  return l10n.recordMistakesCount(count, formatInt(count));
}

/// The pages and mistakes, such as "صفحتان، ٣ أخطاء".
String sizeLine(AppLocalizations l10n, RecordedRecitation recitation) =>
    l10n.recordJoin(
      pagesPhrase(l10n, recitation),
      mistakesPhrase(l10n, recitation),
    );

/// The day, pages and mistakes, such as "الثلاثاء ١٠ نوفمبر، صفحتان،
/// ٣ أخطاء".
String detailLine(AppLocalizations l10n, RecordedRecitation recitation) =>
    l10n.recordJoin(
      formatWeekdayDate(recordedOn(recitation)),
      sizeLine(l10n, recitation),
    );
