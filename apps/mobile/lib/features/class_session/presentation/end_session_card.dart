import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';

/// The dark card above the tab bar (`m-class.html`, `end-session.html`): a
/// gold-pale [title], a [detail] line and one gold action.
class SessionActionCard extends StatelessWidget {
  const SessionActionCard({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.detail,
  });

  final String title;
  final String? detail;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.night,
        borderRadius: BorderRadius.circular(SunbulaRadius.menu),
        boxShadow: SunbulaShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      title,
                      style: SunbulaType.name.copyWith(
                        color: SunbulaColors.goldPale,
                      ),
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail,
                      style: SunbulaType.label.copyWith(
                        color: SunbulaColors.ivory,
                        height: 1.6,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: SunbulaSpace.md),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: SunbulaColors.gold,
                foregroundColor: SunbulaColors.night,
                textStyle: SunbulaType.buttonSmall.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.padded,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SunbulaRadius.tile),
                ),
              ),
              child: Text(actionLabel, maxLines: 1),
            ),
          ],
        ),
      ),
    );
  }
}

/// The card that rises above the tab bar as soon as the first student has
/// recited (owner, `end-session.html` option 2): how many students are left,
/// and the way to end the session at any moment.
class EndSessionCard extends StatelessWidget {
  const EndSessionCard({
    super.key,
    required this.notRecitedCount,
    required this.onEnd,
  });

  final int notRecitedCount;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final none = notRecitedCount == 0;
    return SessionActionCard(
      title: none
          ? l10n.classAllRecited
          : l10n.classStudentsLeft(notRecitedCount, formatInt(notRecitedCount)),
      detail: none ? null : l10n.classEndCardHint(notRecitedCount),
      actionLabel: l10n.classEndSession,
      onAction: onEnd,
    );
  }
}
