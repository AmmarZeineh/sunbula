import 'package:flutter/material.dart';

import '../../../../core/design/icons.dart';
import '../../../../core/design/tokens.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../class_session/domain/recitation_grade.dart';
import '../../../class_session/presentation/class_labels.dart';

/// A recitation's grade at the end of a row: a gold star and the grade in
/// deep green; "repeat" has no star and is rose (m-record.html). Nothing for
/// a grade this app does not know.
class GradeLabel extends StatelessWidget {
  const GradeLabel(this.grade, {super.key});

  final RecitationGrade? grade;

  @override
  Widget build(BuildContext context) {
    final grade = this.grade;
    if (grade == null) {
      return const SizedBox.shrink();
    }
    final redo = grade == RecitationGrade.repeat;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!redo) ...[
          const Icon(SunbulaIcons.star, size: 14, color: SunbulaColors.gold),
          const SizedBox(width: 5),
        ],
        Text(
          gradeLabel(AppLocalizations.of(context), grade),
          style: SunbulaType.small.copyWith(
            fontWeight: FontWeight.w500,
            color: redo ? SunbulaColors.rose : SunbulaColors.night,
          ),
          maxLines: 1,
        ),
      ],
    );
  }
}

/// A recitation's grade as the deep-green pill of the child's lifted card
/// (`.gpill` in m-parent.html).
class GradePill extends StatelessWidget {
  const GradePill(this.grade, {super.key});

  final RecitationGrade? grade;

  @override
  Widget build(BuildContext context) {
    final grade = this.grade;
    if (grade == null) {
      return const SizedBox.shrink();
    }
    final redo = grade == RecitationGrade.repeat;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: redo ? SunbulaColors.rose : SunbulaColors.night,
        borderRadius: BorderRadius.circular(SunbulaRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!redo) ...[
              const Icon(
                SunbulaIcons.star,
                size: 13,
                color: SunbulaColors.gold,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              gradeLabel(AppLocalizations.of(context), grade),
              style: SunbulaType.labelStrong.copyWith(
                color: redo ? SunbulaColors.surface : SunbulaColors.goldPale,
              ),
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
