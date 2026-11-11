import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/design/widgets/lifted_card.dart';
import '../../../../core/format/arabic_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../mushaf/domain/mushaf_repository.dart';
import '../../domain/juz_progress.dart';
import '../../domain/juz_summary.dart';
import '../../domain/student_record.dart';
import 'progress_text.dart';
import 'split_progress_bar.dart';

/// The record's lifted card (m-record.html "The record"): pages memorized
/// out of 604, the bar split into recited in the app and from the paper
/// sheet, the juz and surah summary, the key, and the way to the details.
class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.progress,
    required this.paper,
    required this.mushaf,
    required this.onDetails,
  });

  final StudentProgress progress;
  final List<PaperPortion> paper;
  final MushafRepository mushaf;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final summary = juzSummary(juzProgress(progress, paper, mushaf));
    final total = progress.totalWords;
    return LiftedCard(
      padding: const EdgeInsets.fromLTRB(
        SunbulaSpace.lg,
        14,
        SunbulaSpace.lg,
        SunbulaSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatInt(progress.fullPages),
                        style: SunbulaType.title.copyWith(
                          fontSize: 30,
                          height: 1.1,
                          color: SunbulaColors.night,
                        ),
                      ),
                      TextSpan(
                        text: ' ${l10n.recordPagesOf(formatInt(604))}',
                        style: SunbulaType.label.copyWith(
                          color: SunbulaColors.mute,
                        ),
                      ),
                    ],
                  ),
                  maxLines: 2,
                ),
              ),
              Semantics(
                button: true,
                child: InkWell(
                  key: const ValueKey('memorization-details'),
                  onTap: onDetails,
                  borderRadius: BorderRadius.circular(SunbulaRadius.chip),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Center(
                      widthFactor: 1,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SunbulaSpace.xs,
                        ),
                        child: Text(
                          l10n.recordMemorizationDetails,
                          style: SunbulaType.small.copyWith(
                            fontWeight: FontWeight.w500,
                            color: SunbulaColors.emerald,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          SplitProgressBar(
            appShare: total == 0 ? 0 : progress.appWords / total,
            paperShare: total == 0 ? 0 : progress.paperWords / total,
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  juzSummaryText(l10n, summary),
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.mute,
                  ),
                ),
              ),
              const SizedBox(width: SunbulaSpace.md),
              Text(
                l10n.recordSurahCount(
                  progress.fullSurahs,
                  formatInt(progress.fullSurahs),
                ),
                style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
              ),
            ],
          ),
          const SizedBox(height: SunbulaSpace.sm),
          Wrap(
            spacing: SunbulaSpace.md,
            runSpacing: 4,
            children: [
              _Key(color: SunbulaColors.emerald, label: l10n.recordLegendApp),
              _Key(label: l10n.recordLegendPaper),
            ],
          ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LegendSwatch(color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: SunbulaType.tab.copyWith(
            fontSize: 11,
            color: SunbulaColors.mute,
          ),
        ),
      ],
    );
  }
}
