import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/failure_view.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/shimmer_layouts.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/entrance.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/design/widgets/header_icon_button.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/design/widgets/section_header.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/format/phone_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';
import 'manager_error_message.dart';
import 'manager_home_bloc.dart';
import 'widgets/circle_mark.dart';

/// The manager's المسجد tab (manager-home.html, C): the mosque's circles
/// with this month's attendance, then what needs follow-up. Tapping a
/// circle calls [onOpenCircle]; the header's + adds one.
///
/// [bloc] is for tests; the app builds its own.
class ManagerHomeScreen extends StatelessWidget {
  const ManagerHomeScreen({
    super.key,
    required this.mosqueId,
    required this.mosqueName,
    required this.onOpenCircle,
    required this.onAddCircle,
    required this.onOpenAttention,
    this.bloc,
  });

  final String mosqueId;
  final String mosqueName;

  /// Opens a circle; the home reloads when it is closed.
  final Future<void> Function(CircleSummary circle) onOpenCircle;

  /// Adds a circle; the home reloads when it is closed.
  final Future<void> Function() onAddCircle;
  final void Function(NeedsAttention attention) onOpenAttention;
  final ManagerHomeBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _View(screen: this);
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => ManagerHomeBloc(
        repository: sl<ManagerRepository>(),
        mosqueId: mosqueId,
      )..add(const ManagerHomeLoaded()),
      child: view,
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.screen});

  final ManagerHomeScreen screen;

  Future<void> _reload(BuildContext context) {
    final done = Completer<void>();
    context.read<ManagerHomeBloc>().add(ManagerHomeLoaded(done: done));
    return done.future;
  }

  /// Runs [action] (a screen pushed over the home), then reloads quietly.
  Future<void> _thenReload(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    await action();
    if (context.mounted) {
      context.read<ManagerHomeBloc>().add(const ManagerHomeLoaded());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ManagerHomeBloc, ManagerHomeState>(
      builder: (context, state) {
        final subtitle = switch (state) {
          ManagerHomeReady(:final overview, :final studentCount) =>
            '${l10n.roleHintCircles(overview.circles.length, formatInt(overview.circles.length))}'
                '، ${l10n.roleHintStudents(studentCount, formatInt(studentCount))}',
          _ => null,
        };
        final header = ArchedHeader(
          title: screen.mosqueName,
          subtitle: subtitle,
          trailing: HeaderIconButton(
            icon: SunbulaIcons.add,
            label: l10n.managerAddCircle,
            onPressed: () => _thenReload(context, screen.onAddCircle),
          ),
        );
        return StateSwitcher(
          kind: state.runtimeType,
          entrance: state is ManagerHomeReady,
          child: switch (state) {
            ManagerHomeLoading() => Column(
              children: [
                header,
                const Expanded(
                  child: Shimmer(
                    child: SingleChildScrollView(
                      physics: NeverScrollableScrollPhysics(),
                      child: ShimmerRows(count: 4),
                    ),
                  ),
                ),
              ],
            ),
            ManagerHomeFailed(:final error) => ListView(
              padding: EdgeInsets.zero,
              children: [
                header,
                FailureView(
                  kind: managerFailureKind(error),
                  message: l10n.managerLoadFailed,
                  onRetry: () => _reload(context),
                ),
              ],
            ),
            ManagerHomeReady(:final overview, :final attention) =>
              RefreshIndicator(
                color: SunbulaColors.emerald,
                onRefresh: () => _reload(context).catchError((Object _) {}),
                child: ListView(
                  padding: EdgeInsets.only(
                    bottom:
                        MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
                  ),
                  children: [
                    header,
                    if (overview.circles.isEmpty)
                      EmptyState(
                        icon: SunbulaIcons.circle,
                        title: l10n.managerNoCircles,
                        body: l10n.managerNoCirclesBody,
                        action: OutlineButton(
                          label: l10n.managerAddCircle,
                          onPressed: () =>
                              _thenReload(context, screen.onAddCircle),
                        ),
                      )
                    else ...[
                      SectionHeader(title: l10n.managerCirclesThisMonth),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: SunbulaSpace.gutter,
                        ),
                        child: Column(
                          children: [
                            for (final (i, circle)
                                in overview.circles.indexed) ...[
                              if (i > 0) const Divider(),
                              EntranceItem(
                                key: ValueKey(circle.circleId),
                                index: i,
                                child: _CircleRow(
                                  circle: circle,
                                  onTap: () => _thenReload(
                                    context,
                                    () => screen.onOpenCircle(circle),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (attention != null && !attention.isEmpty)
                      _AttentionBanner(
                        attention: attention,
                        onTap: () => screen.onOpenAttention(attention),
                      ),
                  ],
                ),
              ),
          },
        );
      },
    );
  }
}

class _CircleRow extends StatelessWidget {
  const _CircleRow({required this.circle, required this.onTap});

  final CircleSummary circle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rate = circle.attendanceRate;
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
              vertical: 11,
            ),
            child: Row(
              children: [
                CircleMark(circle.name),
                const SizedBox(width: SunbulaSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        circle.name,
                        style: SunbulaType.name.copyWith(
                          color: SunbulaColors.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        l10n.managerTeacherLine(
                          circle.teacherName ??
                              formatPhone(circle.teacherPhone),
                          l10n.roleHintStudents(
                            circle.studentCount,
                            formatInt(circle.studentCount),
                          ),
                        ),
                        style: SunbulaType.caption.copyWith(
                          color: SunbulaColors.mute,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: SunbulaSpace.sm),
                Text(
                  rate == null
                      ? l10n.managerNoAttendance
                      : l10n.managerAttendance(formatPercent(rate)),
                  style: SunbulaType.caption.copyWith(
                    color: rate == null
                        ? SunbulaColors.mute
                        : SunbulaColors.night,
                    fontWeight: FontWeight.w500,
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

/// "٣ أمور بحاجة لمتابعة · عرض", in the gold of something to look at.
class _AttentionBanner extends StatelessWidget {
  const _AttentionBanner({required this.attention, required this.onTap});

  final NeedsAttention attention;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SunbulaSpace.gutter,
        SunbulaSpace.lg,
        SunbulaSpace.gutter,
        0,
      ),
      child: Material(
        color: SunbulaColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SunbulaRadius.button),
          side: const BorderSide(color: SunbulaColors.goldPale),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(
                  SunbulaIcons.alert,
                  size: 18,
                  color: SunbulaColors.gold,
                ),
                const SizedBox(width: SunbulaSpace.sm),
                Expanded(
                  child: Text(
                    l10n.managerAttentionCount(
                      attention.count,
                      formatInt(attention.count),
                    ),
                    style: SunbulaType.label.copyWith(color: SunbulaColors.ink),
                  ),
                ),
                Text(
                  l10n.managerAttentionShow,
                  style: SunbulaType.label.copyWith(
                    color: SunbulaColors.emerald,
                    fontWeight: FontWeight.w500,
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
