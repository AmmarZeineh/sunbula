import '../../l10n/app_localizations.dart';
import '../domain/local_date.dart';
import '../time/damascus_clock.dart';
import 'arabic_format.dart';

/// When a saved copy was fetched, for "آخر تحديث: …": "اليوم ٨:١٥ ص" for
/// today (Damascus), otherwise the day and the time.
String lastUpdatedWhen(
  AppLocalizations l10n,
  DateTime fetchedAt, {
  required LocalDate today,
}) {
  final time = formatTime(fetchedAt);
  final day = DamascusClock().dateOf(fetchedAt);
  return day == today
      ? l10n.feedbackWhenToday(time)
      : l10n.feedbackWhenOn(formatWeekdayDate(day), time);
}
