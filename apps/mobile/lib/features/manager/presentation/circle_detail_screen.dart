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
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/design/widgets/header_back_button.dart';
import '../../../core/design/widgets/lifted_card.dart';
import '../../../core/design/widgets/monogram_avatar.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/section_header.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/format/phone_format.dart';
import '../../../core/time/damascus_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../class_session/domain/class_session.dart';
import '../../class_session/domain/class_session_repository.dart';
import '../../class_session/domain/recitation_grade.dart';
import '../../class_session/presentation/class_labels.dart';
import '../../class_session/presentation/class_session_screen.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../recitation/presentation/recitation_screen.dart';
import '../../student_record/presentation/widgets/recitation_text.dart';
import '../domain/circle_following.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';
import 'add_student_screen.dart';
import 'change_teacher_screen.dart';
import 'circle_detail_bloc.dart';
import 'circle_form_screen.dart';
import 'manager_error_message.dart';

/// A circle as its manager sees it (m-manager1.html, "A circle"): the
/// teacher and days in the header, today's class in the lifted card (the
/// manager records it on the teacher's class screen), the three actions,
/// then the students with their last recitation. A student not heard for
/// [silentAfterDays] days shows in rose.
///
/// [summary] is the home's line for the circle (this month's attendance).
/// [bloc] is for tests; the app builds its own.
class CircleDetailScreen extends StatelessWidget {
  const CircleDetailScreen({
    super.key,
    required this.mosqueId,
    required this.circleId,
    required this.circleName,
    required this.onOpenStudent,
    this.summary,
    this.clock,
    this.bloc,
  });

  /// Two weeks without a recitation.
  static const int silentAfterDays = 14;

  final String mosqueId;
  final String circleId;

  /// Shown until the circle is fetched.
  final String circleName;
  final CircleSummary? summary;
  final void Function(String studentId, String name) onOpenStudent;
  final DamascusClock? clock;
  final CircleDetailBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _View(screen: this, clock: clock ?? DamascusClock());
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => CircleDetailBloc(
        repository: sl<ManagerRepository>(),
        following: sl<CircleFollowing>(),
        sessions: sl<ClassSessionRepository>(),
        mushaf: sl.getAsync<MushafRepository>(),
        mosqueId: mosqueId,
        circleId: circleId,
      )..add(const CircleDetailStarted()),
      child: view,
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.screen, required this.clock});

  final CircleDetailScreen screen;
  final DamascusClock clock;

  Future<void> _reload(BuildContext context) {
    final done = Completer<void>();
    context.read<CircleDetailBloc>().add(CircleDetailReloaded(done: done));
    return done.future;
  }

  /// Pushes [screen]; when it answers true (something changed), fetches
  /// the circle again.
  Future<void> _push(BuildContext context, Widget screen) async {
    final changed = await pushPage<bool>(context, (_) => screen);
    if ((changed ?? false) && context.mounted) {
      context.read<CircleDetailBloc>().add(const CircleDetailReloaded());
    }
  }

  void _openClass(BuildContext context, Circle circle) {
    pushPage<void>(
      context,
      (routeContext) => Scaffold(
        body: ClassSessionScreen(
          circleId: circle.id,
          circleName: circle.name,
          headerTrailing: HeaderBackButton(
            onPressed: () => Navigator.of(routeContext).maybePop(),
          ),
          onStartRecitation: (student) => pushPage<void>(
            routeContext,
            (_) => RecitationScreen(student: student),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final back = HeaderBackButton(
      onPressed: () => Navigator.of(context).maybePop(),
    );
    return Scaffold(
      body: BlocBuilder<CircleDetailBloc, CircleDetailState>(
        builder: (context, state) {
          final circle = state.circle;
          final error = state.error;
          // Named so the cross-fade plays only when the kind of state
          // changes.
          final kind = circle != null
              ? 'ready'
              : error != null
              ? 'failed'
              : 'loading';
          Widget content() {
            if (circle == null) {
              final header = ArchedHeader(
                title: screen.circleName,
                trailing: back,
              );
              if (error != null) {
                return ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    header,
                    FailureView(
                      kind: managerFailureKind(error),
                      message: l10n.circleLoadFailed,
                      onRetry: () => _reload(context),
                    ),
                  ],
                );
              }
              return Column(
                children: [
                  header,
                  const Expanded(
                    child: Shimmer(
                      child: SingleChildScrollView(
                        physics: NeverScrollableScrollPhysics(),
                        child: Column(
                          children: [ShimmerLiftedCard(), ShimmerRows()],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            return _Ready(
              state: state,
              circle: circle,
              summary: screen.summary,
              today: clock.today(),
              back: back,
              onReload: () => _reload(context),
              onOpenClass: () => _openClass(context, circle),
              onAddStudent: () => _push(
                context,
                AddStudentScreen(circleId: circle.id, circleName: circle.name),
              ),
              onChangeTeacher: () =>
                  _push(context, ChangeTeacherScreen(circle: circle)),
              onEdit: () =>
                  _push(context, CircleFormScreen.edit(circle: circle)),
              onOpenStudent: screen.onOpenStudent,
            );
          }

          return StateSwitcher(
            kind: kind,
            entrance: kind == 'ready',
            child: content(),
          );
        },
      ),
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({
    required this.state,
    required this.circle,
    required this.summary,
    required this.today,
    required this.back,
    required this.onReload,
    required this.onOpenClass,
    required this.onAddStudent,
    required this.onChangeTeacher,
    required this.onEdit,
    required this.onOpenStudent,
  });

  final CircleDetailState state;
  final Circle circle;
  final CircleSummary? summary;
  final LocalDate today;
  final Widget back;
  final Future<void> Function() onReload;
  final VoidCallback onOpenClass;
  final VoidCallback onAddStudent;
  final VoidCallback onChangeTeacher;
  final VoidCallback onEdit;
  final void Function(String studentId, String name) onOpenStudent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = state.session;
    final students = session?.students ?? const <SessionStudent>[];
    final rate = summary?.attendanceRate;
    final count = session?.students.length ?? summary?.studentCount;
    final meta = [
      _days(l10n, circle.scheduleDays),
      if (count != null) l10n.roleHintStudents(count, formatInt(count)),
      if (rate != null) l10n.circleMonthAttendance(formatPercent(rate)),
    ];
    return RefreshIndicator(
      color: SunbulaColors.emerald,
      onRefresh: () => onReload().catchError((Object _) {}),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArchedHeader(
              title: circle.name,
              subtitle: l10n.circleTeacher(
                circle.teacherName ?? formatPhone(circle.teacherPhone),
              ),
              trailing: back,
              children: [
                Text(
                  meta.join(' · '),
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.goldPale,
                  ),
                ),
                const SizedBox(height: SunbulaSpace.lg),
              ],
            ),
            LiftedCard(
              child: _TodayCard(
                circle: circle,
                session: session,
                today: today,
                onOpen: onOpenClass,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SunbulaSpace.gutter,
                SunbulaSpace.md,
                SunbulaSpace.gutter,
                0,
              ),
              child: Wrap(
                spacing: SunbulaSpace.sm,
                runSpacing: SunbulaSpace.sm,
                children: [
                  _Action(
                    icon: SunbulaIcons.add,
                    label: l10n.circleAddStudent,
                    onTap: onAddStudent,
                  ),
                  _Action(
                    icon: SunbulaIcons.swap,
                    label: l10n.circleChangeTeacher,
                    onTap: onChangeTeacher,
                  ),
                  _Action(
                    icon: SunbulaIcons.edit,
                    label: l10n.circleEdit,
                    onTap: onEdit,
                  ),
                ],
              ),
            ),
            SectionHeader(
              title: l10n.tabStudents,
              trailing: session == null ? null : formatInt(students.length),
            ),
            if (!state.sessionLoaded)
              const Shimmer(child: ShimmerRows())
            else if (students.isEmpty)
              EmptyState(
                icon: SunbulaIcons.people,
                title: l10n.classNoStudents,
                body: '',
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SunbulaSpace.gutter,
                ),
                child: Column(
                  children: [
                    for (final (i, student) in students.indexed) ...[
                      if (i > 0) const Divider(),
                      EntranceItem(
                        key: ValueKey(student.id),
                        index: i,
                        child: _StudentRow(
                          student: student,
                          mushaf: state.mushaf,
                          today: today,
                          onTap: () => openOnce(
                            context,
                            () => onOpenStudent(student.id, student.fullName),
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
    );
  }

  /// "السبت، الاثنين، الأربعاء", from Saturday as the week runs in Syria.
  static String _days(AppLocalizations l10n, List<int> days) {
    final ordered = [6, 0, 1, 2, 3, 4, 5].where(days.contains);
    return ordered.map((day) => l10n.weekdayName('$day')).join('، ');
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.circle,
    required this.session,
    required this.today,
    required this.onOpen,
  });

  final Circle circle;
  final ClassSession? session;
  final LocalDate today;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = this.session;
    final classDay = circle.scheduleDays.contains(today.weekday % 7);
    final started = session != null && session.markedCount > 0;
    final (String status, String hint) = switch ((classDay, started)) {
      (_, true) => (
        l10n.circleTodayStarted,
        l10n.classPresentCount(
          session!.queue.length,
          formatInt(session.queue.length),
        ),
      ),
      (true, false) => (
        l10n.circleTodayNotStarted,
        l10n.circleTodayNoAttendance,
      ),
      (false, false) => (l10n.circleTodayNotStarted, l10n.circleNotToday),
    };
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.circleTodayTitle} · $status',
                style: SunbulaType.name.copyWith(color: SunbulaColors.ink),
              ),
              Text(
                hint,
                style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
              ),
            ],
          ),
        ),
        const SizedBox(width: SunbulaSpace.sm),
        PrimaryButton(
          label: l10n.circleOpen,
          onPressed: session == null ? null : onOpen,
          expanded: false,
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SunbulaColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SunbulaRadius.button),
        side: const BorderSide(color: SunbulaColors.rule),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: SunbulaColors.emerald),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: SunbulaType.label.copyWith(
                    color: SunbulaColors.night,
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

class _StudentRow extends StatelessWidget {
  const _StudentRow({
    required this.student,
    required this.mushaf,
    required this.today,
    required this.onTap,
  });

  final SessionStudent student;
  final MushafRepository? mushaf;
  final LocalDate today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = student.lastRecitation;
    final mushaf = this.mushaf;
    final String line;
    String? when;
    var silent = false;
    if (last == null) {
      line = l10n.circleNeverRecited;
    } else {
      final on = DamascusClock().dateOf(last.recordedAt);
      final days = DateTime.utc(
        today.year,
        today.month,
        today.day,
      ).difference(DateTime.utc(on.year, on.month, on.day)).inDays;
      silent = days >= CircleDetailScreen.silentAfterDays;
      when = days < 7 ? formatWeekday(on) : formatDayMonth(on);
      if (silent) {
        line = l10n.circleSilentDays(days, formatInt(days));
      } else {
        final grade = last.grade;
        line = [
          if (mushaf != null) rangeLine(l10n, mushaf, last.range),
          if (grade != null) _grade(l10n, grade),
        ].join('، ');
      }
    }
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
              vertical: 10,
            ),
            child: Row(
              children: [
                MonogramAvatar(student.fullName),
                const SizedBox(width: SunbulaSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.fullName,
                        style: SunbulaType.name.copyWith(
                          color: SunbulaColors.ink,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (line.isNotEmpty)
                        Text(
                          line,
                          style: SunbulaType.caption.copyWith(
                            color: silent
                                ? SunbulaColors.rose
                                : SunbulaColors.mute,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (when != null) ...[
                  const SizedBox(width: SunbulaSpace.sm),
                  Text(
                    when,
                    style: SunbulaType.caption.copyWith(
                      color: silent ? SunbulaColors.rose : SunbulaColors.night,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _grade(AppLocalizations l10n, RecitationGrade grade) =>
      gradeLabel(l10n, grade);
}
