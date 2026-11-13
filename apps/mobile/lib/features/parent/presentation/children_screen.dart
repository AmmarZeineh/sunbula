import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/entrance.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/monogram_avatar.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/time/damascus_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../student_record/domain/student_record.dart';
import '../domain/child_today.dart';
import 'children_bloc.dart';
import 'children_refresh.dart';
import 'today_line.dart';

/// The parent's home when they have several children (m-parent.html "My
/// children"): one row per child with what happened today. Tapping a row
/// calls [onOpenChild] with the child's id.
///
/// Reads the [ChildrenBloc] above it.
class ChildrenScreen extends StatelessWidget {
  const ChildrenScreen({super.key, required this.onOpenChild});

  final void Function(String studentId) onOpenChild;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The children arrive one after the other when the screen first shows.
    return EntranceScope(
      child: BlocBuilder<ChildrenBloc, ChildrenState>(
        builder: (context, state) => RefreshIndicator(
          color: SunbulaColors.emerald,
          onRefresh: () => refreshChildren(context),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ArchedHeader(
                  title: l10n.tabChildren,
                  subtitle: formatDate(state.today),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SunbulaSpace.gutter,
                    6,
                    SunbulaSpace.gutter,
                    0,
                  ),
                  child: Column(
                    children: [
                      for (final (i, entry) in state.entries.indexed) ...[
                        if (i > 0) const Divider(),
                        EntranceItem(
                          key: ValueKey(entry.role.studentId),
                          index: i,
                          child: _ChildRow(
                            entry: entry,
                            state: state,
                            onTap: () => openOnce(
                              context,
                              () => onOpenChild(entry.role.studentId),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChildRow extends StatelessWidget {
  const _ChildRow({
    required this.entry,
    required this.state,
    required this.onTap,
  });

  final ChildEntry entry;
  final ChildrenState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = entry.role;
    final mosque = role.mosqueName;
    final mushaf = state.mushaf;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SunbulaSpace.xs,
              vertical: 14,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MonogramAvatar(role.studentName, large: true),
                const SizedBox(width: SunbulaSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role.studentName,
                        style: SunbulaType.nameLarge.copyWith(
                          color: SunbulaColors.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (mosque != null)
                        Text(
                          mosque,
                          style: SunbulaType.caption.copyWith(
                            color: SunbulaColors.mute,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: SunbulaSpace.sm),
                      StateSwitcher(
                        kind: entry.load.runtimeType,
                        child: switch (entry.load) {
                          ChildLoading() => const Shimmer(
                            child: ShimmerBlock(height: 34, radius: 12),
                          ),
                          ChildFailed() => Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: OutlineButton.compact(
                              label: l10n.feedbackRetry,
                              onPressed: () => context.read<ChildrenBloc>().add(
                                ChildRetried(role.studentId),
                              ),
                            ),
                          ),
                          ChildLoaded(:final record) => switch (record) {
                            CurrentStudentRecord() when mushaf != null =>
                              TodayLine(
                                today: childToday(
                                  record,
                                  state.today,
                                  DamascusClock().dateOf,
                                ),
                                gender: record.gender,
                                mushaf: mushaf,
                              ),
                            _ => const SizedBox.shrink(),
                          },
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: SunbulaSpace.xs),
                const Padding(
                  padding: EdgeInsets.only(top: 14),
                  child: Icon(
                    SunbulaIcons.forward,
                    size: 14,
                    color: SunbulaColors.mute,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
