import 'dart:async';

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
import '../../../core/design/widgets/section_header.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/format/last_updated.dart';
import '../../../core/time/damascus_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/student_record.dart';
import '../domain/student_record_repository.dart';
import 'all_recitations_screen.dart';
import 'memorization_screen.dart';
import 'recitation_detail_screen.dart';
import 'record_error_message.dart';
import 'record_refresh.dart';
import 'student_record_bloc.dart';
import 'widgets/attendance_squares.dart';
import 'widgets/progress_card.dart';
import 'widgets/recitation_rows.dart';
import 'widgets/recitation_text.dart';
import 'widgets/record_shimmer.dart';
import 'widgets/record_stale.dart';
import 'widgets/section_link_header.dart';

/// How many of the latest recitations the record shows before "الكل".
const int recordLatestCount = 3;

/// A student's record (m-record.html "The record"): progress first in a
/// lifted card, then the latest recitations and this month's attendance.
///
/// [circleName] is the circle the caller knows the student from (the
/// teacher's), for the header's subtitle. [bloc] is for tests; the app builds
/// its own.
class StudentRecordScreen extends StatelessWidget {
  const StudentRecordScreen({
    super.key,
    required this.studentId,
    this.studentName,
    this.circleName,
    this.bloc,
  });

  final String studentId;

  /// The name for the header while the record loads, if the caller has it.
  final String? studentName;
  final String? circleName;

  /// A bloc to use instead of building one from the service locator. The
  /// caller starts and closes it.
  final StudentRecordBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _RecordView(studentName: studentName, circleName: circleName);
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => StudentRecordBloc(
        repository: sl<StudentRecordRepository>(),
        studentId: studentId,
        mushaf: sl.getAsync<MushafRepository>(),
        clock: DamascusClock(),
      )..add(const StudentRecordStarted()),
      child: view,
    );
  }
}

class _RecordView extends StatelessWidget {
  const _RecordView({required this.studentName, required this.circleName});

  final String? studentName;
  final String? circleName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void back() => Navigator.of(context).maybePop();
    return Scaffold(
      body: BlocBuilder<StudentRecordBloc, StudentRecordState>(
        builder: (context, state) => StateSwitcher(
          kind: state.runtimeType,
          entrance: state is StudentRecordLoaded,
          child: switch (state) {
            StudentRecordLoading() => Column(
              children: [
                ArchedHeader(
                  title: studentName ?? l10n.tabStudents,
                  trailing: HeaderBackButton(onPressed: back),
                ),
                const Expanded(child: RecordShimmer()),
              ],
            ),
            StudentRecordFailed(:final error) => Column(
              children: [
                ArchedHeader(
                  title: studentName ?? l10n.tabStudents,
                  trailing: HeaderBackButton(onPressed: back),
                ),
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
              final HistoryStudentRecord record => _HistoryBody(
                record: record,
                onBack: back,
              ),
              final CurrentStudentRecord record => _CurrentBody(
                state: loaded,
                record: record,
                circleName: circleName,
                onBack: back,
              ),
            },
          },
        ),
      ),
    );
  }
}

/// The view of a student the mosque only used to teach: who they are and
/// whether they are still enrolled, nothing more.
class _HistoryBody extends StatelessWidget {
  const _HistoryBody({required this.record, required this.onBack});

  final HistoryStudentRecord record;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArchedHeader(
          title: record.fullName,
          subtitle: record.active
              ? l10n.recordHistoryActive
              : l10n.recordHistoryInactive,
          trailing: HeaderBackButton(onPressed: onBack),
        ),
      ],
    );
  }
}

class _CurrentBody extends StatelessWidget {
  const _CurrentBody({
    required this.state,
    required this.record,
    required this.circleName,
    required this.onBack,
  });

  final StudentRecordLoaded state;
  final CurrentStudentRecord record;
  final String? circleName;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final progress = record.progress;
    final cachedAt = record.cachedAt;
    final recitations = record.recitations;
    final attendance = record.attendance;
    final attended = attendance?.where((day) => day.status.attended).length;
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
            ArchedHeader(
              title: record.fullName,
              subtitle: _subtitle(l10n),
              trailing: HeaderBackButton(onPressed: onBack),
            ),
            if (cachedAt != null)
              RecordStaleBanner(
                onRefresh: () => refreshRecord(context),
                liftedCardFollows: progress != null,
              ),
            if (progress != null)
              ProgressCard(
                progress: progress,
                paper: record.paper,
                mushaf: state.mushaf,
                onDetails: () => openMemorization(context, record, state),
              ),
            SectionLinkHeader(
              title: l10n.recordLatestRecitations,
              linkLabel:
                  record.moreRecitations ||
                      recitations.length > recordLatestCount
                  ? l10n.recordAll
                  : null,
              onLink: () => pushPage<void>(
                context,
                (_) => AllRecitationsScreen(
                  studentId: record.studentId,
                  studentName: record.fullName,
                ),
              ),
            ),
            if (recitations.isEmpty)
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
                  for (final r in recitations.take(recordLatestCount))
                    RecitationRow(
                      recitation: r,
                      title: rangeLine(l10n, state.mushaf, r.range),
                      detail: detailLine(l10n, r),
                      onTap: () => pushPage<void>(
                        context,
                        (_) => RecitationDetailScreen(
                          studentId: record.studentId,
                          studentName: record.fullName,
                          recitation: r,
                        ),
                      ),
                    ),
                ],
              ),
            if (attendance != null && attendance.isNotEmpty) ...[
              SectionHeader(
                title: l10n.recordAttendanceTitle,
                trailing: l10n.recordAttendedOf(
                  formatInt(attended!),
                  formatInt(attendance.length),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SunbulaSpace.xl,
                  vertical: SunbulaSpace.xs,
                ),
                child: AttendanceSquares(days: attendance),
              ),
            ],
            if (cachedAt != null)
              LastUpdatedLine(
                lastUpdatedWhen(l10n, cachedAt, today: state.today),
              ),
          ],
        ),
      ),
    );
  }

  String? _subtitle(AppLocalizations l10n) {
    final since = record.since;
    final parts = [
      ?circleName,
      if (since != null) l10n.recordSince(formatMonthOf(since)),
    ];
    return switch (parts.length) {
      0 => null,
      1 => parts.single,
      _ => l10n.recordJoin(parts.first, parts.last),
    };
  }
}

/// Opens the memorization detail of [record], following the record as the
/// [StudentRecordBloc] above [context] loads it again. The paper sheet can
/// be changed while the student is active and the record came from the
/// server (the phone's copy has no paper entries).
void openMemorization(
  BuildContext context,
  CurrentStudentRecord record,
  StudentRecordLoaded state,
) {
  final bloc = context.read<StudentRecordBloc>();
  Future<RecordError?> send(
    StudentRecordEvent Function(Completer<RecordError?>) event,
  ) {
    final done = Completer<RecordError?>();
    bloc.add(event(done));
    return done.future;
  }

  pushPage<void>(
    context,
    (_) => BlocBuilder<StudentRecordBloc, StudentRecordState>(
      bloc: bloc,
      builder: (context, current) {
        final latest = switch (current) {
          StudentRecordLoaded(record: final CurrentStudentRecord r)
              when r.progress != null =>
            r,
          _ => record,
        };
        final editable = latest.active && latest.cachedAt == null;
        return MemorizationScreen(
          record: latest,
          mushaf: state.mushaf,
          paper: editable
              ? PaperActions(
                  add: (portions) =>
                      send((done) => PaperAdded(portions, done: done)),
                  remove: (entryId) =>
                      send((done) => PaperRemoved(entryId, done: done)),
                )
              : null,
        );
      },
    ),
  );
}
