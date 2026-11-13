import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/failure_view.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../class_session/presentation/class_labels.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../mushaf/presentation/mushaf_page_view.dart';
import '../../mushaf/presentation/renderer/mistake_colors.dart';
import '../../mushaf/presentation/renderer/mushaf_page_renderer.dart';
import '../../recitation/presentation/recitation_labels.dart';
import '../domain/student_record.dart';
import '../domain/student_record_repository.dart';
import 'record_error_message.dart';
import 'record_refresh.dart';
import 'recitation_detail_bloc.dart';
import '../../../core/design/widgets/header_back_button.dart';
import 'widgets/recitation_text.dart';

/// One recitation as its pages with the mistakes (m-parent.html "The page
/// with the mistakes"): the mushaf page, read-only, with the mistakes marked
/// on it, a key naming each color, and when the recitation covers several
/// pages the way between them.
///
/// Pass the [recitation] when the caller has it (it may still be on the
/// phone), or its [recitationId] to load it. [studentName] is for the title;
/// without it the title looks the name up. [bloc] and [renderer] are for
/// tests; the app builds its own.
class RecitationDetailScreen extends StatelessWidget {
  const RecitationDetailScreen({
    super.key,
    required this.studentId,
    this.studentName,
    this.recitation,
    this.recitationId,
    this.bloc,
    this.renderer,
  }) : assert(
         recitation != null || recitationId != null || bloc != null,
         'A recitation, its id or a bloc.',
       );

  final String studentId;
  final String? studentName;
  final RecordedRecitation? recitation;
  final String? recitationId;
  final RecitationDetailBloc? bloc;
  final MushafPageRenderer? renderer;

  @override
  Widget build(BuildContext context) {
    final view = _DetailView(
      studentName: studentName,
      renderer: renderer ?? sl<MushafPageRenderer>(),
    );
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => RecitationDetailBloc(
        repository: sl<StudentRecordRepository>(),
        studentId: studentId,
        mushaf: sl.getAsync<MushafRepository>(),
        recitation: recitation,
        recitationId: recitationId,
        studentName: studentName,
      )..add(const RecitationDetailStarted()),
      child: view,
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.studentName, required this.renderer});

  final String? studentName;
  final MushafPageRenderer renderer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: BlocBuilder<RecitationDetailBloc, RecitationDetailState>(
        builder: (context, state) {
          final ready = state is RecitationDetailReady ? state : null;
          final name = ready?.studentName ?? studentName;
          final recitation = ready?.recitation;
          final grade = recitation?.grade;
          return Column(
            children: [
              ArchedHeader(
                title: name == null
                    ? l10n.recitationDetailTitleNoName
                    : l10n.recitationDetailTitle(_firstName(name)),
                subtitle: recitation == null
                    ? null
                    : grade == null
                    ? formatWeekdayDate(recordedOn(recitation))
                    : l10n.recordJoin(
                        formatWeekdayDate(recordedOn(recitation)),
                        gradeLabel(l10n, grade),
                      ),
                trailing: HeaderBackButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              Expanded(
                child: StateSwitcher(
                  kind: state.runtimeType,
                  child: switch (state) {
                    RecitationDetailLoading() => const _PageShimmer(),
                    RecitationDetailFailed(:final error) => FailureView(
                      kind: recordFailureKind(error),
                      message: recordErrorMessage(l10n, error),
                      onRetry: () => _retry(context),
                    ),
                    final RecitationDetailReady ready => _Ready(
                      state: ready,
                      renderer: renderer,
                    ),
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  static String _firstName(String name) =>
      name.trim().split(RegExp(r'\s+')).first;

  static Future<void> _retry(BuildContext context) async {
    final done = Completer<RecordError?>();
    context.read<RecitationDetailBloc>().add(
      RecitationDetailStarted(done: done),
    );
    final error = await done.future;
    if (error != null && context.mounted) {
      showRecordFailure(context, error);
    }
  }
}

class _PageShimmer extends StatelessWidget {
  const _PageShimmer();

  @override
  Widget build(BuildContext context) => const Shimmer(
    child: Padding(
      padding: EdgeInsets.fromLTRB(14, 40, 14, SunbulaSpace.md),
      child: ShimmerBlock(height: 360, radius: 8),
    ),
  );
}

class _Ready extends StatelessWidget {
  const _Ready({required this.state, required this.renderer});

  final RecitationDetailReady state;
  final MushafPageRenderer renderer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<RecitationDetailBloc>();
    final counts = state.counts;
    return Column(
      children: [
        Expanded(
          child: MushafPageView(
            page: state.page,
            mushaf: state.mushaf,
            renderer: renderer,
            marks: state.marks,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SunbulaSpace.lg,
            10,
            SunbulaSpace.lg,
            0,
          ),
          child: counts.isEmpty
              ? Text(
                  l10n.recitationDetailNoMistakes,
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.mute,
                  ),
                  textAlign: TextAlign.center,
                )
              : Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final entry
                        in counts.entries.toList()
                          ..sort((a, b) => a.key.index.compareTo(b.key.index)))
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: mistakeTint(entry.key),
                          borderRadius: BorderRadius.circular(
                            SunbulaRadius.pill,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          child: Text(
                            l10n.recitationTypeCount(
                              mistakeLabel(l10n, entry.key),
                              formatInt(entry.value),
                            ),
                            style: SunbulaType.caption.copyWith(
                              color: mistakeInk(entry.key),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        if (state.pages.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SunbulaSpace.lg,
              SunbulaSpace.sm,
              SunbulaSpace.lg,
              0,
            ),
            child: Row(
              children: [
                OutlineButton(
                  label: l10n.recitationDetailPrevious,
                  onPressed: state.hasPrevious
                      ? () => bloc.add(
                          const RecitationDetailPageMoved(forward: false),
                        )
                      : null,
                ),
                Expanded(
                  child: Text(
                    l10n.recitationDetailPageOf(
                      formatInt(state.index + 1),
                      formatInt(state.pages.length),
                    ),
                    style: SunbulaType.label.copyWith(
                      color: SunbulaColors.mute,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                OutlineButton(
                  label: l10n.recitationDetailNext,
                  onPressed: state.hasNext
                      ? () => bloc.add(
                          const RecitationDetailPageMoved(forward: true),
                        )
                      : null,
                ),
              ],
            ),
          ),
        SizedBox(
          height: MediaQuery.paddingOf(context).bottom + SunbulaSpace.lg,
        ),
      ],
    );
  }
}
