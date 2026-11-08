import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';

/// A form's title and the line under it. With [step] of [steps], short bars
/// above the title show how far along the form is.
class FormHeading extends StatelessWidget {
  const FormHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.step,
    this.steps,
  }) : assert((step == null) == (steps == null));

  final String title;
  final String subtitle;
  final int? step;
  final int? steps;

  @override
  Widget build(BuildContext context) {
    final step = this.step;
    final steps = this.steps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (step != null && steps != null) ...[
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= steps; i++) ...[
                  if (i > 1) const SizedBox(width: 6),
                  Container(
                    width: 22,
                    height: SunbulaSpace.xs,
                    decoration: BoxDecoration(
                      color: i <= step
                          ? SunbulaColors.emerald
                          : SunbulaColors.rule,
                      borderRadius: BorderRadius.circular(SunbulaRadius.pill),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            style: SunbulaType.formTitle.copyWith(color: SunbulaColors.night),
          ),
        ),
        const SizedBox(height: SunbulaSpace.xs),
        Text(
          subtitle,
          style: SunbulaType.label.copyWith(
            color: SunbulaColors.mute,
            height: 1.7,
          ),
        ),
        const SizedBox(height: SunbulaSpace.lg),
      ],
    );
  }
}
