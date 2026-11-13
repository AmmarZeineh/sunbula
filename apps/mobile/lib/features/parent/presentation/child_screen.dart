import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/failure_view.dart';
import '../../../core/design/feedback/stale_data_banner.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/header_back_button.dart';
import '../../../core/design/widgets/lifted_card.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/format/last_updated.dart';
import '../../../core/time/damascus_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/profile.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../student_record/domain/student_record.dart';
import '../../student_record/domain/student_record_repository.dart';
import '../../student_record/presentation/all_recitations_screen.dart';
import '../../student_record/presentation/recitation_detail_screen.dart';
import '../../student_record/presentation/record_error_message.dart';
import '../../student_record/presentation/record_refresh.dart';
import '../../student_record/presentation/student_record_bloc.dart';
import '../../student_record/presentation/widgets/attendance_squares.dart';
import '../../student_record/presentation/widgets/grade_label.dart';
import '../../student_record/presentation/widgets/recitation_rows.dart';
import '../../student_record/presentation/widgets/recitation_text.dart';
import '../../student_record/presentation/widgets/record_shimmer.dart';
import '../../student_record/presentation/widgets/record_stale.dart';
import '../../student_record/presentation/widgets/section_link_header.dart';
import '../../student_record/presentation/widgets/split_progress_bar.dart';

/// How many earlier recitations the child's page shows before "الكل".
const int childEarlierCount = 3;

/// A child's page (m-parent.html "A child's page"): today's recitation first,
/// lifted over the header, then progress and this month's attendance, then
/// the earlier recitations. Parents only look.
///
/// [embedded] is the page as the parent's home tab (one child): no back
/// button and no scaffold of its own. [bloc] is for tests; the app builds its
/// own.
class ChildScreen extends StatelessWidget {
  const ChildScreen({
    super.key,
    required this.child,
    this.embedded = false,
    this.bloc,
  });

  final GuardianRole child;
  final bool embedded;
  final StudentRecordBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _ChildView(child: child, embedded: embedded);
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => StudentRecordBloc(
        repository: sl<StudentRecordRepository>(),
        studentId: child.studentId,
        mushaf: sl.getAsync<MushafRepository>(),
        clock: DamascusClock(),
      )..add(const StudentRecordStarted()),
      child: view,
    );
  }
}

class _ChildView extends StatelessWidget {
  const _ChildView({required this.child, required this.embedded});

  final GuardianRole child;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final header = ArchedHeader(
      title: child.studentName,
      subtitle: child.mosqueName,
      trailing: embedded
          ? null
          : HeaderBackButton(onPressed: () => Navigator.of(context).maybePop()),
    );
    final body = BlocBuilder<StudentRecordBloc, StudentRecordState>(
      builder: (context, state) => StateSwitcher(
        kind: state.runtimeType,
        entrance: state is StudentRecordLoaded,
        child: switch (state) {
          StudentRecordLoading() => Column(
            children: [
              header,
              const Expanded(child: RecordShimmer()),
            ],
          ),
          StudentRecordFailed(:final error) => Column(
            children: [
              header,
              Expanded(
                child: FailureView(
                  kind: recordFailureKind(error),
                  message: recordErrorMessage(l10n, error),
                  onRetry: () => refreshRecord(context),
                ),
              ),
            ],
          ),
          final StudentRecordLoaded loaded => switch (loaded.record) {
            HistoryStudentRecord() => Column(children: [header]),
            final CurrentStudentRecord record => _Loaded(
              header: header,
              state: loaded,
              record: record,
              child: child,
            ),
          },
        },
      ),
    );
    return embedded ? body : Scaffold(body: body);
  }
}

class _Loaded extends StatelessWidget {
  const _Loaded({
    required this.header,
    required this.state,
    required this.record,
    required this.child,
  });

  final Widget header;
  final StudentRecordLoaded state;
  final CurrentStudentRecord record;
  final GuardianRole child;

  void _open(BuildContext context, RecordedRecitation recitation) =>
      pushPage<void>(
        context,
        (_) => RecitationDetailScreen(
          studentId: record.studentId,
          studentName: child.studentName,
          recitation: recitation,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cachedAt = record.cachedAt;
    final today = record.recitedOn(state.today, DamascusClock().dateOf);
    final earlier = [
      for (final r in record.recitations)
        if (!identical(r, today)) r,
    ];
    final progress = record.progress;
    final attendance = record.attendance;
    final hasMini = progress != null || (attendance?.isNotEmpty ?? false);
    return RefreshIndicator(
      color: SunbulaColors.emerald,
      onRefresh: () => refreshRecord(context),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            if (cachedAt != null)
              RecordStaleBanner(
                onRefresh: () => refreshRecord(context),
                liftedCardFollows: today != null,
              ),
            if (today != null)
              _TodayCard(
                recitation: today,
                state: state,
                onView: () => _open(context, today),
              ),
            if (hasMini)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  SunbulaSpace.gutter,
                  cachedAt != null && today == null ? 0 : SunbulaSpace.md,
                  SunbulaSpace.gutter,
                  0,
                ),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (progress != null)
                        Expanded(
                          child: _MiniCard(
                            big: formatInt(progress.fullPages),
                            label: l10n.childPagesLabel,
                            child: SplitProgressBar(
                              height: 6,
                              appShare: progress.totalWords == 0
                                  ? 0
                                  : progress.appWords / progress.totalWords,
                              paperShare: progress.totalWords == 0
                                  ? 0
                                  : progress.paperWords / progress.totalWords,
                            ),
                          ),
                        ),
                      if (progress != null && attendance?.isNotEmpty == true)
                        const SizedBox(width: SunbulaSpace.sm),
                      if (attendance != null && attendance.isNotEmpty)
                        Expanded(
                          child: _MiniCard(
                            big: l10n.recordAttendedOf(
                              formatInt(
                                attendance
                                    .where((d) => d.status.attended)
                                    .length,
                              ),
                              formatInt(attendance.length),
                            ),
                            label: l10n.childAttendanceLabel,
                            child: AttendanceSquares(
                              days: attendance,
                              side: 12,
                              gap: 4,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            SectionLinkHeader(
              title: l10n.childEarlierRecitations,
              linkLabel:
                  record.moreRecitations || earlier.length > childEarlierCount
                  ? l10n.recordAll
                  : null,
              onLink: () => pushPage<void>(
                context,
                (_) => AllRecitationsScreen(
                  studentId: record.studentId,
                  studentName: child.studentName,
                ),
              ),
            ),
            if (earlier.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SunbulaSpace.xl,
                  vertical: SunbulaSpace.sm,
                ),
                child: Text(
                  l10n.recordNoRecitations,
                  style: SunbulaType.label.copyWith(color: SunbulaColors.mute),
                ),
              )
            else
              RecitationRows(
                rows: [
                  for (final r in earlier.take(childEarlierCount))
                    RecitationRow(
                      recitation: r,
                      title: rangeLine(l10n, state.mushaf, r.range),
                      detail: formatWeekdayDate(recordedOn(r)),
                      onTap: () => _open(context, r),
                    ),
                ],
              ),
            if (cachedAt != null)
              LastUpdatedLine(
                lastUpdatedWhen(l10n, cachedAt, today: state.today),
              ),
          ],
        ),
      ),
    );
  }
}

/// Today's recitation in the lifted card: portion, grade, the teacher's note
/// and the way to the page with the mistakes.
class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.recitation,
    required this.state,
    required this.onView,
  });

  final RecordedRecitation recitation;
  final StudentRecordLoaded state;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final note = recitation.note;
    return LiftedCard(
      key: const ValueKey('today-card'),
      padding: const EdgeInsets.fromLTRB(
        SunbulaSpace.lg,
        14,
        SunbulaSpace.lg,
        14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.childTodayTitle,
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.mute,
                  ),
                ),
              ),
              Text(
                formatWeekdayDate(recordedOn(recitation)),
                style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            rangeLine(l10n, state.mushaf, recitation.range),
            style: SunbulaType.cardTitle.copyWith(
              fontSize: 19,
              color: SunbulaColors.night,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              GradePill(recitation.grade),
              const SizedBox(width: SunbulaSpace.md),
              Expanded(
                child: Text(
                  sizeLine(l10n, recitation),
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.mute,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          if (note != null) ...[
            const SizedBox(height: 10),
            DecoratedBox(
              key: const ValueKey('teacher-note'),
              decoration: const BoxDecoration(
                color: SunbulaColors.ivory,
                borderRadius: BorderRadius.all(Radius.circular(14)),
                border: BorderDirectional(
                  start: BorderSide(color: SunbulaColors.gold, width: 3),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SunbulaSpace.md,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.childTeacherNote,
                      style: SunbulaType.tab.copyWith(
                        fontSize: 11,
                        color: SunbulaColors.mute,
                      ),
                    ),
                    Text(
                      note,
                      style: SunbulaType.label.copyWith(
                        height: 1.75,
                        color: SunbulaColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          OutlineButton(
            label: l10n.childViewPage,
            expanded: true,
            onPressed: onView,
          ),
        ],
      ),
    );
  }
}

/// A small card of the child's page: a big figure, its label and a visual
/// ([child]).
class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.big,
    required this.label,
    required this.child,
  });

  final String big;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.surface,
        borderRadius: BorderRadius.circular(SunbulaRadius.field),
        border: Border.all(color: SunbulaColors.rule),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              big,
              style: SunbulaType.title.copyWith(
                fontSize: 20,
                height: 1.3,
                color: SunbulaColors.night,
              ),
              maxLines: 1,
            ),
            Text(
              label,
              style: SunbulaType.tab.copyWith(color: SunbulaColors.mute),
              maxLines: 2,
            ),
            const SizedBox(height: 6),
            child,
          ],
        ),
      ),
    );
  }
}
