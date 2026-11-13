import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/failure_view.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/shimmer_layouts.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/header_back_button.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/student_record_repository.dart';
import 'all_recitations_bloc.dart';
import 'recitation_detail_screen.dart';
import 'record_error_message.dart';
import 'record_refresh.dart';
import 'widgets/recitation_rows.dart';
import 'widgets/recitation_text.dart';

/// Every recitation of a student, newest first, a page at a time.
///
/// [bloc] is for tests; the app builds its own.
class AllRecitationsScreen extends StatelessWidget {
  const AllRecitationsScreen({
    super.key,
    required this.studentId,
    required this.studentName,
    this.bloc,
  });

  final String studentId;
  final String studentName;
  final AllRecitationsBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _AllRecitationsView(
      studentId: studentId,
      studentName: studentName,
    );
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => AllRecitationsBloc(
        repository: sl<StudentRecordRepository>(),
        studentId: studentId,
        mushaf: sl.getAsync<MushafRepository>(),
      )..add(const AllRecitationsStarted()),
      child: view,
    );
  }
}

class _AllRecitationsView extends StatefulWidget {
  const _AllRecitationsView({
    required this.studentId,
    required this.studentName,
  });

  final String studentId;
  final String studentName;

  @override
  State<_AllRecitationsView> createState() => _AllRecitationsViewState();
}

class _AllRecitationsViewState extends State<_AllRecitationsView> {
  /// How close to the end the list asks for more.
  static const double _threshold = 240;

  bool _nearEnd(ScrollMetrics metrics) => metrics.extentAfter < _threshold;

  void _maybeLoadMore(ScrollMetrics metrics) {
    if (_nearEnd(metrics)) {
      context.read<AllRecitationsBloc>().add(
        const AllRecitationsMoreRequested(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final header = ArchedHeader(
      title: l10n.allRecitationsTitle,
      subtitle: widget.studentName,
      trailing: HeaderBackButton(
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    );
    return Scaffold(
      body: BlocBuilder<AllRecitationsBloc, AllRecitationsState>(
        builder: (context, state) => StateSwitcher(
          kind: state.runtimeType,
          entrance: state is AllRecitationsLoaded,
          child: switch (state) {
            AllRecitationsLoading() => Column(
              children: [
                header,
                const Expanded(
                  child: Shimmer(
                    child: SingleChildScrollView(
                      physics: NeverScrollableScrollPhysics(),
                      child: ShimmerRows(count: 5),
                    ),
                  ),
                ),
              ],
            ),
            AllRecitationsFailed(:final error) => Column(
              children: [
                header,
                Expanded(
                  child: FailureView(
                    kind: recordFailureKind(error),
                    message: recordErrorMessage(l10n, error),
                    onRetry: () async {
                      final bloc = context.read<AllRecitationsBloc>()
                        ..add(const AllRecitationsStarted());
                      final next = await bloc.stream.first;
                      if (next case AllRecitationsFailed(
                        :final error,
                      ) when context.mounted) {
                        showRecordFailure(context, error);
                      }
                    },
                  ),
                ),
              ],
            ),
            final AllRecitationsLoaded loaded =>
              NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  _maybeLoadMore(notification.metrics);
                  return false;
                },
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom:
                        MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header,
                      const SizedBox(height: SunbulaSpace.sm),
                      RecitationRows(
                        rows: [
                          for (final r in loaded.items)
                            RecitationRow(
                              recitation: r,
                              title: rangeLine(l10n, loaded.mushaf, r.range),
                              detail: detailLine(l10n, r),
                              onTap: () => pushPage<void>(
                                context,
                                (_) => RecitationDetailScreen(
                                  studentId: widget.studentId,
                                  studentName: widget.studentName,
                                  recitation: r,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (loaded.loadingMore)
                        const Shimmer(child: ShimmerRows(count: 1))
                      else if (loaded.moreFailure != null)
                        Padding(
                          padding: const EdgeInsets.only(top: SunbulaSpace.lg),
                          child: Center(
                            child: OutlineButton.compact(
                              label: l10n.feedbackRetry,
                              onPressed: () =>
                                  context.read<AllRecitationsBloc>().add(
                                    const AllRecitationsMoreRequested(
                                      retry: true,
                                    ),
                                  ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
          },
        ),
      ),
    );
  }
}
