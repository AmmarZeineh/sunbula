import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/shimmer_layouts.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/design/widgets/offline_pill.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/sync/connectivity_watcher.dart';
import '../../../core/sync/outbox_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/class_session.dart';
import '../domain/class_session_repository.dart';
import 'attendance_step_view.dart';
import 'class_session_bloc.dart';
import 'end_session_card.dart';
import 'recitation_queue_view.dart';
import 'session_summary_screen.dart';

/// The teacher's home: today's class in two steps, attendance then the
/// recitation queue, with the card that ends the session.
///
/// [onStartRecitation] opens a student's recitation; null disables the
/// buttons until that screen exists. [bloc] is for tests; the app builds its
/// own.
class ClassSessionScreen extends StatelessWidget {
  const ClassSessionScreen({
    super.key,
    required this.circleId,
    required this.circleName,
    this.onStartRecitation,
    this.headerTrailing,
    this.bloc,
  });

  final String circleId;
  final String circleName;

  /// The header's control, such as a back button when the screen is pushed
  /// (a manager opening a circle).
  final Widget? headerTrailing;
  final void Function(SessionStudent)? onStartRecitation;

  /// A bloc to use instead of building one from the service locator. The
  /// caller starts and closes it.
  final ClassSessionBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _ClassSessionView(
      circleName: circleName,
      headerTrailing: headerTrailing,
      onStartRecitation: onStartRecitation,
    );
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => ClassSessionBloc(
        repository: sl<ClassSessionRepository>(),
        circleId: circleId,
        unsentCount: sl<OutboxRepository>().watchUnsentCount(),
        connectivity: sl<ConnectivityWatcher>().changes,
        initiallyOnline: sl<ConnectivityWatcher>().isOnline,
        mushaf: sl.getAsync<MushafRepository>(),
      )..add(const ClassSessionStarted()),
      child: view,
    );
  }
}

class _ClassSessionView extends StatelessWidget {
  const _ClassSessionView({
    required this.circleName,
    this.headerTrailing,
    required this.onStartRecitation,
  });

  final String circleName;
  final Widget? headerTrailing;
  final void Function(SessionStudent)? onStartRecitation;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClassSessionBloc, ClassSessionState>(
      listenWhen: (previous, current) =>
          current is ClassSessionReady &&
          current.saveFailure != null &&
          (previous is! ClassSessionReady ||
              previous.saveFailure != current.saveFailure),
      listener: (context, state) {
        SunbulaSnackbar.show(
          context,
          title: AppLocalizations.of(context).error_UNKNOWN,
        );
        context.read<ClassSessionBloc>().add(const SaveFailureShown());
      },
      child: BlocBuilder<ClassSessionBloc, ClassSessionState>(
        builder: (context, state) => switch (state) {
          ClassSessionLoading() => ListView(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              ArchedHeader(title: circleName, trailing: headerTrailing),
              const Shimmer(
                child: Column(children: [ShimmerLiftedCard(), ShimmerRows()]),
              ),
            ],
          ),
          ClassSessionUnavailable() => _Message(
            circleName: circleName,
            headerTrailing: headerTrailing,
            message: AppLocalizations.of(context).classNoRoster,
          ),
          ClassSessionReady(:final session) when session.students.isEmpty =>
            _Message(
              circleName: circleName,
              headerTrailing: headerTrailing,
              subtitle: formatDate(session.date),
              message: AppLocalizations.of(context).classNoStudents,
            ),
          final ClassSessionReady ready => _Ready(
            state: ready,
            circleName: circleName,
            headerTrailing: headerTrailing,
            onStartRecitation: onStartRecitation,
          ),
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.circleName,
    this.headerTrailing,
    required this.message,
    this.subtitle,
  });

  final String circleName;
  final Widget? headerTrailing;
  final String? subtitle;
  final String message;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ArchedHeader(
          title: circleName,
          subtitle: subtitle,
          trailing: headerTrailing,
        ),
        EmptyState(icon: SunbulaIcons.circle, title: message, body: ''),
      ],
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({
    required this.state,
    required this.circleName,
    this.headerTrailing,
    required this.onStartRecitation,
  });

  final ClassSessionReady state;
  final String circleName;
  final Widget? headerTrailing;
  final void Function(SessionStudent)? onStartRecitation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<ClassSessionBloc>();
    final session = state.session;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final card = _card(context, l10n, bloc);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                ArchedHeader(
                  title: circleName,
                  subtitle: formatDate(session.date),
                  trailing: headerTrailing,
                  children: [
                    if (!state.online || state.unsent > 0) ...[
                      OfflinePill(
                        unsentCount: state.unsent,
                        online: state.online,
                      ),
                      const SizedBox(height: SunbulaSpace.lg),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: _StepTab(
                            label: l10n.classStepAttendance,
                            value: session.attendanceComplete
                                ? l10n.classPresentCount(
                                    session.queue.length,
                                    formatInt(session.queue.length),
                                  )
                                : l10n.classMarkedOf(
                                    formatInt(session.markedCount),
                                    formatInt(session.students.length),
                                  ),
                            current: state.step == ClassStep.attendance,
                            onTap: () => bloc.add(
                              const ClassStepChosen(ClassStep.attendance),
                            ),
                          ),
                        ),
                        const SizedBox(width: SunbulaSpace.sm),
                        Expanded(
                          child: _StepTab(
                            label: l10n.classStepRecitation,
                            value: session.recited.isEmpty
                                ? l10n.classStepNotStarted
                                : l10n.classMarkedOf(
                                    formatInt(session.recited.length),
                                    formatInt(session.queue.length),
                                  ),
                            current: state.step == ClassStep.recitation,
                            onTap: () => bloc.add(
                              const ClassStepChosen(ClassStep.recitation),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                switch (state.step) {
                  ClassStep.attendance => AttendanceStepView(
                    session: session,
                    onMark: (id, status) =>
                        bloc.add(AttendanceMarked(id, status)),
                    onAllPresent: () => bloc.add(const AllMarkedPresent()),
                  ),
                  ClassStep.recitation => RecitationQueueView(
                    session: session,
                    mushaf: state.mushaf,
                    onStartRecitation: onStartRecitation,
                  ),
                },
                SizedBox(
                  height: card == null ? bottomInset + SunbulaSpace.lg : 0,
                ),
              ],
            ),
          ),
        ),
        if (card != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              SunbulaSpace.md,
              SunbulaSpace.sm,
              SunbulaSpace.md,
              bottomInset + SunbulaSpace.sm,
            ),
            child: card,
          ),
      ],
    );
  }

  /// The card above the tab bar: ending the session as soon as someone has
  /// recited, otherwise the way on to recitation once attendance is done.
  Widget? _card(
    BuildContext context,
    AppLocalizations l10n,
    ClassSessionBloc bloc,
  ) {
    final session = state.session;
    if (session.canEnd) {
      return EndSessionCard(
        notRecitedCount: session.notRecited.length,
        onEnd: () => _end(context, bloc),
      );
    }
    if (state.step == ClassStep.attendance && session.attendanceComplete) {
      final count = session.queue.length;
      return SessionActionCard(
        title: l10n.classReadyToRecite,
        detail: l10n.classQueueCount(count, formatInt(count)),
        actionLabel: l10n.classStartRecitationStep,
        onAction: () => bloc.add(const ClassStepChosen(ClassStep.recitation)),
      );
    }
    return null;
  }

  Future<void> _end(BuildContext context, ClassSessionBloc bloc) async {
    final backToRecitation = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SessionSummaryScreen(
          session: state.session,
          circleName: circleName,
        ),
      ),
    );
    if (backToRecitation ?? false) {
      bloc.add(const ClassStepChosen(ClassStep.recitation));
    }
  }
}

/// One of the header's two steps, tappable; the current one is lit.
class _StepTab extends StatelessWidget {
  const _StepTab({
    required this.label,
    required this.value,
    required this.current,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool current;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: current,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: current
                ? SunbulaColors.ivory
                : SunbulaColors.ivory.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(SunbulaRadius.tile),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SunbulaType.label.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: current
                          ? SunbulaColors.night
                          : SunbulaColors.ivory.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                // Laid out first, whole; only a value wider than the step
                // shrinks, so the label keeps what is left.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: SunbulaType.label.copyWith(
                      fontSize: 12,
                      fontWeight: current ? FontWeight.w600 : FontWeight.w400,
                      color: current
                          ? SunbulaColors.emerald
                          : SunbulaColors.gold,
                    ),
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
