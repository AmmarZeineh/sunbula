import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mistake_mark.dart';

/// The Arabic name of a mistake type.
String mistakeLabel(AppLocalizations l10n, MistakeType type) => switch (type) {
  MistakeType.forgot => l10n.mistakeForgot,
  MistakeType.diacritics => l10n.mistakeDiacritics,
  MistakeType.pronunciation => l10n.mistakePronunciation,
  MistakeType.hesitation => l10n.mistakeHesitation,
  MistakeType.tajweed => l10n.mistakeTajweed,
  MistakeType.prompted => l10n.mistakePrompted,
};
