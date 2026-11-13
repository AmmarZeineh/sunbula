import 'package:flutter/material.dart';

import '../../../core/design/icons.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/design/widgets/header_back_button.dart';
import '../../../core/design/widgets/monogram_avatar.dart';
import '../../../core/design/widgets/section_header.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/time/damascus_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/manager_models.dart';
import 'widgets/circle_mark.dart';

/// What needs the manager's follow-up, by kind: students not heard for a
/// while, students absent often, and class days without attendance.
/// Tapping a student calls [onOpenStudent].
class NeedsAttentionScreen extends StatelessWidget {
  const NeedsAttentionScreen({
    super.key,
    required this.attention,
    required this.onOpenStudent,
  });

  final NeedsAttention attention;
  final void Function(String studentId, String name) onOpenStudent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final clock = DamascusClock();
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
        ),
        children: [
          ArchedHeader(
            title: l10n.attentionTitle,
            trailing: HeaderBackButton(
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          if (attention.isEmpty)
            EmptyState(
              icon: SunbulaIcons.done,
              title: l10n.attentionNone,
              body: '',
            ),
          if (attention.silentStudents.isNotEmpty)
            _Section(
              title: l10n.attentionSilent,
              count: attention.silentStudents.length,
              rows: [
                for (final s in attention.silentStudents)
                  _Row(
                    mark: MonogramAvatar(s.name),
                    title: s.name,
                    subtitle: s.circleName,
                    trailing: switch (s.lastRecitationAt) {
                      final at? => l10n.attentionLastRecited(
                        formatWeekdayDate(clock.dateOf(at)),
                      ),
                      null => l10n.attentionNeverRecited,
                    },
                    onTap: () => openOnce(
                      context,
                      () => onOpenStudent(s.studentId, s.name),
                    ),
                  ),
              ],
            ),
          if (attention.frequentAbsences.isNotEmpty)
            _Section(
              title: l10n.attentionAbsences,
              count: attention.frequentAbsences.length,
              rows: [
                for (final s in attention.frequentAbsences)
                  _Row(
                    mark: MonogramAvatar(s.name),
                    title: s.name,
                    subtitle: s.circleName,
                    trailing: l10n.attentionAbsentTimes(
                      s.absences,
                      formatInt(s.absences),
                    ),
                    onTap: () => openOnce(
                      context,
                      () => onOpenStudent(s.studentId, s.name),
                    ),
                  ),
              ],
            ),
          if (attention.missedSessions.isNotEmpty)
            _Section(
              title: l10n.attentionMissed,
              count: attention.missedSessions.length,
              rows: [
                for (final s in attention.missedSessions)
                  _Row(
                    mark: CircleMark(s.circleName),
                    title: s.circleName,
                    subtitle: formatWeekdayDate(s.date),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.count,
    required this.rows,
  });

  final String title;
  final int count;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title, trailing: formatInt(count)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.gutter),
          child: Column(
            children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0) const Divider(),
                row,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.mark,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final Widget mark;
  final String title;
  final String subtitle;
  final String? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SunbulaRadius.tile),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SunbulaSpace.xs,
            vertical: 10,
          ),
          child: Row(
            children: [
              mark,
              const SizedBox(width: SunbulaSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: SunbulaType.name.copyWith(
                        color: SunbulaColors.ink,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      subtitle,
                      style: SunbulaType.caption.copyWith(
                        color: SunbulaColors.mute,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: SunbulaSpace.sm),
                Flexible(
                  child: Text(
                    trailing,
                    style: SunbulaType.caption.copyWith(
                      color: SunbulaColors.rose,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
