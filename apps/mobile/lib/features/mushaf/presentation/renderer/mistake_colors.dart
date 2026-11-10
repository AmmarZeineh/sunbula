import 'package:flutter/widgets.dart';

import '../../../../core/design/tokens.dart';
import '../../domain/mistake_mark.dart';

/// The ink of a word marked with [type] on the page.
Color mistakeInk(MistakeType type) => switch (type) {
  MistakeType.forgot => SunbulaMistakeColors.forgot,
  MistakeType.diacritics => SunbulaMistakeColors.diacritics,
  MistakeType.pronunciation => SunbulaMistakeColors.pronunciation,
  MistakeType.hesitation => SunbulaMistakeColors.hesitation,
  MistakeType.tajweed => SunbulaMistakeColors.tajweed,
  MistakeType.prompted => SunbulaMistakeColors.prompted,
};

/// The soft tint of [type], for chips and counts.
Color mistakeTint(MistakeType type) => switch (type) {
  MistakeType.forgot => SunbulaMistakeColors.forgotSoft,
  MistakeType.diacritics => SunbulaMistakeColors.diacriticsSoft,
  MistakeType.pronunciation => SunbulaMistakeColors.pronunciationSoft,
  MistakeType.hesitation => SunbulaMistakeColors.hesitationSoft,
  MistakeType.tajweed => SunbulaMistakeColors.tajweedSoft,
  MistakeType.prompted => SunbulaMistakeColors.promptedSoft,
};
