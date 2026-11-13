import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/shimmer_layouts.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/animated_text_style.dart';
import '../../../core/design/motion/entrance.dart';
import '../../../core/design/motion/sunbula_animated_size.dart';
import '../../../core/design/motion/sunbula_motion.dart';
import '../../../core/design/motion/sunbula_reveal.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/design/widgets/lifted_card.dart';
import '../../../core/design/widgets/offline_pill.dart';
import '../../../core/design/widgets/raised_by.dart';
import '../../../core/design/widgets/sheet_chrome.dart';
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
import 'reopen_session_sheet.dart';
import 'session_summary_screen.dart';

/// The teacher's home: today's class in two steps, attendance then the
/// recitation queue, with the card that ends the session.
///
/// "Done" on the summary ends the class (owner, 2026-11-13): both steps are
/// then read-only, and the card offers the summary and opening the class
/// again instead.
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
        // The placeholder gives way to the class with a short cross-fade;
        // the keys keep a rebuild of the same kind of state in place.
        builder: (context, state) => SunbulaSwitcher(
          child: switch (state) {
            ClassSessionLoading() => ListView(
              key: const ValueKey('loading'),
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
              key: const ValueKey('unavailable'),
              circleName: circleName,
              headerTrailing: headerTrailing,
              message: AppLocalizations.of(context).classNoRoster,
            ),
            ClassSessionReady(:final session) when session.students.isEmpty =>
              _Message(
                key: const ValueKey('empty'),
                circleName: circleName,
                headerTrailing: headerTrailing,
                subtitle: formatDate(session.date),
                message: AppLocalizations.of(context).classNoStudents,
              ),
            // The rows arrive one after the other the first time the class
            // shows, not when it changes.
            final ClassSessionReady ready => EntranceScope(
              key: const ValueKey('ready'),
              child: _Ready(
                state: ready,
                circleName: circleName,
                headerTrailing: headerTrailing,
                onStartRecitation: onStartRecitation,
              ),
            ),
          },
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    super.key,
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
                    // Comes and goes with the connection and the outbox.
                    SunbulaReveal(
                      child: !state.online || state.unsent > 0
                          ? Padding(
                              padding: const EdgeInsets.only(
                                bottom: SunbulaSpace.lg,
                              ),
                              child: OfflinePill(
                                unsentCount: state.unsent,
                                online: state.online,
                              ),
                            )
                          : null,
                    ),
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
                            // Out of everyone who took part, so it never
                            // reads more recited than there are.
                            value: session.recited.isEmpty
                                ? l10n.classStepNotStarted
                                : l10n.classMarkedOf(
                                    formatInt(session.recited.length),
                                    formatInt(session.recitationTotal),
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
                // The steps cross-fade, the new one moving in a little. Each
                // starts with a card lifted over the header, so the switcher
                // is raised by the same amount, and the steps padded back
                // down: the lifted part stays inside the switcher's box,
                // where it is still tapped, and nothing moves at rest.
                RaisedBy(
                  overlap: LiftedCard.overlap,
                  child: SunbulaSwitcher(
                    motion: SwitchMotion.shift,
                    child: Padding(
                      key: ValueKey(state.step),
                      padding: const EdgeInsets.only(top: LiftedCard.overlap),
                      child: switch (state.step) {
                        ClassStep.attendance => AttendanceStepView(
                          session: session,
                          onMark: (id, status) =>
                              bloc.add(AttendanceMarked(id, status)),
                          onAllPresent: () =>
                              bloc.add(const AllMarkedPresent()),
                        ),
                        ClassStep.recitation => RecitationQueueView(
                          session: session,
                          mushaf: state.mushaf,
                          onStartRecitation: onStartRecitation,
                        ),
                      },
                    ),
                  ),
                ),
                SizedBox(
                  height: card == null ? bottomInset + SunbulaSpace.lg : 0,
                ),
              ],
            ),
          ),
        ),
        // The card rises from below when it appears and cross-fades when it
        // becomes another card; the list above gives it room smoothly.
        SunbulaAnimatedSize(
          child: SunbulaSwitcher(
            motion: SwitchMotion.rise,
            child: card == null
                ? const SizedBox(
                    key: ValueKey('no-card'),
                    width: double.infinity,
                  )
                : Padding(
                    key: ValueKey(card.kind),
                    padding: EdgeInsets.fromLTRB(
                      SunbulaSpace.md,
                      SunbulaSpace.sm,
                      SunbulaSpace.md,
                      bottomInset + SunbulaSpace.sm,
                    ),
                    child: card.widget,
                  ),
          ),
        ),
      ],
    );
  }

  /// The card above the tab bar: what an ended class offers; ending the
  /// session as soon as someone has recited; otherwise the way on to
  /// recitation once attendance is done.
  ({String kind, Widget widget})? _card(
    BuildContext context,
    AppLocalizations l10n,
    ClassSessionBloc bloc,
  ) {
    final session = state.session;
    if (session.ended) {
      return (
        kind: 'ended',
        widget: SessionEndedCard(
          onViewSummary: () => _openSummary(context, bloc),
          onReopen: () => _reopen(context, bloc),
        ),
      );
    }
    if (session.canEnd) {
      return (
        kind: 'end',
        widget: EndSessionCard(
          notRecitedCount: session.notRecited.length,
          onEnd: () => _openSummary(context, bloc),
        ),
      );
    }
    if (state.step == ClassStep.attendance && session.attendanceComplete) {
      final count = session.queue.length;
      return (
        kind: 'ready',
        widget: SessionActionCard(
          title: l10n.classReadyToRecite,
          detail: l10n.classQueueCount(count, formatInt(count)),
          actionLabel: l10n.classStartRecitationStep,
          onAction: () => bloc.add(const ClassStepChosen(ClassStep.recitation)),
        ),
      );
    }
    return null;
  }

  /// Opens the summary. From an open class, "done" there ends it; from an
  /// ended one the summary is only looked at.
  Future<void> _openSummary(BuildContext context, ClassSessionBloc bloc) async {
    final session = state.session;
    final result = await pushPage<SummaryResult>(
      context,
      (_) => SessionSummaryScreen(
        session: session,
        circleName: circleName,
        ended: session.ended,
      ),
    );
    switch (result) {
      case SummaryResult.done:
        bloc.add(const SessionEnded());
      case SummaryResult.backToRecitation:
        bloc.add(const ClassStepChosen(ClassStep.recitation));
      case null:
        break;
    }
  }

  /// Opens the ended class again, once the teacher confirms.
  Future<void> _reopen(BuildContext context, ClassSessionBloc bloc) async {
    final confirmed = await showSunbulaSheet<bool>(
      context,
      builder: (_) => const ReopenSessionSheet(),
    );
    if (confirmed ?? false) {
      bloc.add(const SessionReopened());
    }
  }
}

/// One of the header's two steps, tappable; the current one is lit, its
/// colors changing as it is chosen.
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
        child: AnimatedContainer(
          duration: SunbulaMotion.of(context, SunbulaMotion.fast),
          curve: SunbulaMotion.enter,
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
                  child: AnimatedTextStyle(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SunbulaType.label.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: current
                          ? SunbulaColors.night
                          : SunbulaColors.ivory.withValues(alpha: 0.75),
                    ),
                    child: Text(label),
                  ),
                ),
                // Laid out first, whole; only a value wider than the step
                // shrinks, so the label keeps what is left.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: AnimatedTextStyle(
                    maxLines: 1,
                    style: SunbulaType.label.copyWith(
                      fontSize: 12,
                      fontWeight: current ? FontWeight.w600 : FontWeight.w400,
                      color: current
                          ? SunbulaColors.emerald
                          : SunbulaColors.gold,
                    ),
                    child: Text(value),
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
