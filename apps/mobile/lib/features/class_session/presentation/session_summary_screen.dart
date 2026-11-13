import 'package:flutter/material.dart';

import '../../../core/design/icons.dart';
import '../../../core/design/motion/count_up.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/class_session.dart';

/// How the teacher left the summary opened from "end session".
enum SummaryResult {
  /// "تم": the class is over.
  done,

  /// "العودة إلى التسميع": not over yet.
  backToRecitation,
}

/// What ending the session shows (`end-session.html`): who came, who recited,
/// who did not, the pages, and whether it has been sent.
///
/// Opened from "end session" it pops with [SummaryResult.done] for "done",
/// which is what ends the class (owner, 2026-11-13), and with
/// [SummaryResult.backToRecitation] for the way back; leaving it any other
/// way ends nothing. Opened for a class that is [ended] already, it only
/// shows: one button, which closes it.
class SessionSummaryScreen extends StatelessWidget {
  const SessionSummaryScreen({
    super.key,
    required this.session,
    required this.circleName,
    this.ended = false,
  });

  final ClassSession session;
  final String circleName;

  /// The class is ended already: the summary is only looked at.
  final bool ended;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = session.summary();
    String names(List<SessionStudent> students) => students.isEmpty
        ? l10n.summaryNobody
        : students.map((s) => s.fullName).join('، ');
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ArchedHeader(
            title: l10n.summaryTitle,
            subtitle: l10n.summarySubtitle(
              circleName,
              formatDate(session.date),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Tile(
                        value: summary.presentCount,
                        label: l10n.summaryPresent,
                      ),
                    ),
                    const SizedBox(width: SunbulaSpace.sm),
                    Expanded(
                      child: _Tile(
                        value: summary.recitedCount,
                        label: l10n.summaryRecited,
                      ),
                    ),
                    const SizedBox(width: SunbulaSpace.sm),
                    Expanded(
                      child: _Tile(
                        value: summary.absentCount,
                        label: l10n.summaryAbsent,
                        warn: summary.absentCount > 0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _Line(
                  label: l10n.summaryNotRecited,
                  value: names(summary.notRecited),
                ),
                _Line(label: l10n.summaryAbsent, value: names(summary.absent)),
                _Line(
                  label: l10n.summaryPagesToday,
                  value: l10n.summaryPages(
                    summary.pagesToday,
                    formatInt(summary.pagesToday),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      summary.allSent ? SunbulaIcons.done : SunbulaIcons.retry,
                      size: 15,
                      color: SunbulaColors.gold,
                    ),
                    const SizedBox(width: SunbulaSpace.sm),
                    Expanded(
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          summary.allSent
                              ? l10n.summarySent
                              : l10n.summaryUnsent,
                          style: SunbulaType.small.copyWith(
                            color: SunbulaColors.mute,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: SunbulaSpace.lg),
                PrimaryButton(
                  label: ended ? l10n.feedbackClose : l10n.summaryDone,
                  tone: PrimaryButtonTone.night,
                  expanded: true,
                  onPressed: () => Navigator.of(
                    context,
                  ).pop(ended ? null : SummaryResult.done),
                ),
                const SizedBox(height: SunbulaSpace.sm),
                if (!ended)
                  TextButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).pop(SummaryResult.backToRecitation),
                    style: TextButton.styleFrom(
                      foregroundColor: SunbulaColors.emerald,
                      textStyle: SunbulaType.label,
                      padding: const EdgeInsets.all(SunbulaSpace.md),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: Text(
                      l10n.summaryBackToRecitation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                SizedBox(
                  height:
                      MediaQuery.paddingOf(context).bottom + SunbulaSpace.lg,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.label, this.warn = false});

  final int value;
  final String label;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.surface,
        borderRadius: BorderRadius.circular(SunbulaRadius.button),
        border: Border.all(color: SunbulaColors.rule),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            CountUp(
              value: value,
              format: formatInt,
              style: SunbulaType.number.copyWith(
                color: warn ? SunbulaColors.rose : SunbulaColors.night,
              ),
            ),
            Text(
              label,
              style: SunbulaType.tab.copyWith(color: SunbulaColors.mute),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// A label and its value between hairlines. The names wrap over up to three
/// lines before they are cut.
class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: SunbulaColors.rule)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: SunbulaType.label.copyWith(color: SunbulaColors.ink),
              maxLines: 1,
            ),
            const SizedBox(width: SunbulaSpace.md),
            Expanded(
              child: Text(
                value,
                style: SunbulaType.label.copyWith(color: SunbulaColors.mute),
                textAlign: TextAlign.end,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
