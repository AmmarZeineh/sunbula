import '../../../../core/format/arabic_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/juz_summary.dart';

/// The progress card's summary line, such as "جزءان كاملان وبعض الجزء ٢٨".
String juzSummaryText(AppLocalizations l10n, JuzSummary summary) {
  if (summary.isEmpty) {
    return l10n.recordNothingMemorized;
  }
  final full = summary.full == 0
      ? null
      : l10n.recordJuzFull(summary.full, formatInt(summary.full));
  final partial = switch (summary.partial.length) {
    0 => null,
    1 => l10n.recordJuzPartialOne(formatInt(summary.partial.single)),
    final n => l10n.recordJuzPartialMany(n, formatInt(n)),
  };
  if (full != null && partial != null) {
    return l10n.recordJuzJoin(full, partial);
  }
  return (full ?? partial)!;
}
