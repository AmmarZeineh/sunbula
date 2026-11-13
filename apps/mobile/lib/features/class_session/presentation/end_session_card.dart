import 'package:flutter/material.dart';

import '../../../core/design/icons.dart';
import '../../../core/design/motion/press_scale.dart';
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
            _GoldButton(label: actionLabel, onPressed: onAction),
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

/// The card over the tab bar once the class is ended (owner, 2026-11-13): it
/// says so, and offers the summary and opening the class again.
class SessionEndedCard extends StatelessWidget {
  const SessionEndedCard({
    super.key,
    required this.onViewSummary,
    required this.onReopen,
  });

  final VoidCallback onViewSummary;
  final VoidCallback onReopen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.night,
        borderRadius: BorderRadius.circular(SunbulaRadius.menu),
        boxShadow: SunbulaShadows.card,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  SunbulaIcons.done,
                  size: 16,
                  color: SunbulaColors.gold,
                ),
                const SizedBox(width: SunbulaSpace.sm),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.classSessionEnded,
                      style: SunbulaType.name.copyWith(
                        color: SunbulaColors.goldPale,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Text(
              l10n.classEndedHint,
              style: SunbulaType.label.copyWith(
                color: SunbulaColors.ivory,
                height: 1.6,
              ),
            ),
            const SizedBox(height: SunbulaSpace.sm),
            Row(
              children: [
                Expanded(
                  child: _QuietButton(
                    label: l10n.classReopenSession,
                    onPressed: onReopen,
                  ),
                ),
                const SizedBox(width: SunbulaSpace.sm),
                Expanded(
                  child: _GoldButton(
                    label: l10n.classViewSummary,
                    onPressed: onViewSummary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The card's gold action.
class _GoldButton extends StatelessWidget {
  const _GoldButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: SunbulaColors.gold,
          foregroundColor: SunbulaColors.night,
          textStyle: SunbulaType.buttonSmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.padded,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SunbulaRadius.tile),
          ),
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

/// The card's second action, outlined in pale gold on the dark ground.
class _QuietButton extends StatelessWidget {
  const _QuietButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: SunbulaColors.goldPale,
          textStyle: SunbulaType.buttonSmall,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.padded,
          side: BorderSide(
            color: SunbulaColors.goldPale.withValues(alpha: 0.5),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SunbulaRadius.tile),
          ),
        ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
