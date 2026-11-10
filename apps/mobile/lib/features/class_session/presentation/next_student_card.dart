import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/lifted_card.dart';
import '../../../core/design/widgets/monogram_avatar.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/class_session.dart';

/// The next student to recite, lifted over the header: name, what they
/// recited last time, and the button to start. A null [onStart] disables it.
class NextStudentCard extends StatelessWidget {
  const NextStudentCard({
    super.key,
    required this.student,
    required this.lastPortion,
    required this.onStart,
  });

  final SessionStudent student;

  /// What they recited last time, or null if they never did.
  final String? lastPortion;

  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lastPortion = this.lastPortion;
    return LiftedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              MonogramAvatar(student.fullName, emphasized: true, large: true),
              const SizedBox(width: SunbulaSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _line(l10n.classNext, SunbulaType.caption),
                    _line(student.fullName, SunbulaType.nameLarge, mute: false),
                    if (lastPortion != null)
                      _line(
                        l10n.classLastTime(lastPortion),
                        SunbulaType.caption,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SunbulaSpace.md),
          PrimaryButton(
            label: l10n.classStartStudentRecitation,
            onPressed: onStart,
            expanded: true,
          ),
        ],
      ),
    );
  }

  Widget _line(String text, TextStyle style, {bool mute = true}) => Text(
    text,
    style: mute ? style.copyWith(color: SunbulaColors.mute) : style,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );
}
