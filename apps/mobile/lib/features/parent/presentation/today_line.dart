import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../class_session/domain/student_gender.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../student_record/presentation/widgets/grade_label.dart';
import '../../student_record/presentation/widgets/recitation_text.dart';
import '../domain/child_today.dart';

/// What happened with a child today, under their name in the children list
/// (`.today` in m-parent.html): recited with the grade, absent, or the last
/// recitation.
class TodayLine extends StatelessWidget {
  const TodayLine({
    super.key,
    required this.today,
    required this.gender,
    required this.mushaf,
  });

  final ChildToday today;
  final StudentGender? gender;
  final MushafRepository mushaf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final female = gender == StudentGender.female;
    final neutral = gender == null;
    final (background, ink, border, lead, range, end) = switch (today) {
      RecitedToday(:final recitation) => (
        SunbulaColors.leaf,
        SunbulaColors.night,
        SunbulaColors.leaf,
        neutral
            ? l10n.childrenRecitedNeutral
            : female
            ? l10n.childrenRecitedFemale
            : l10n.childrenRecitedMale,
        rangeLine(l10n, mushaf, recitation.range),
        GradeLabel(recitation.grade),
      ),
      AbsentToday() => (
        SunbulaColors.roseTint,
        SunbulaColors.rose,
        SunbulaColors.roseTint,
        neutral
            ? l10n.childrenAbsentNeutral
            : female
            ? l10n.childrenAbsentFemale
            : l10n.childrenAbsentMale,
        null,
        null,
      ),
      LastRecitation(:final recitation) => (
        SunbulaColors.ivory,
        SunbulaColors.mute,
        SunbulaColors.rule,
        l10n.childrenLastRecitation(rangeLine(l10n, mushaf, recitation.range)),
        null,
        Text(
          formatWeekday(recordedOn(recitation)),
          style: SunbulaType.small.copyWith(color: SunbulaColors.mute),
          maxLines: 1,
        ),
      ),
      NothingYet() => (
        SunbulaColors.ivory,
        SunbulaColors.mute,
        SunbulaColors.rule,
        l10n.childrenNoRecitation,
        null,
        null,
      ),
    };
    return DecoratedBox(
      key: const ValueKey('today-line'),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: lead),
                    if (range != null) ...[
                      const TextSpan(text: ' '),
                      TextSpan(
                        text: range,
                        style: SunbulaType.small.copyWith(
                          fontWeight: FontWeight.w500,
                          color: ink,
                        ),
                      ),
                    ],
                  ],
                ),
                style: SunbulaType.small.copyWith(color: ink),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (end != null) ...[const SizedBox(width: SunbulaSpace.sm), end],
          ],
        ),
      ),
    );
  }
}
