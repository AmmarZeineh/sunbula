import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/feedback/failure_view.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/shimmer_layouts.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../l10n/app_localizations.dart';
import '../../student_record/domain/student_record_repository.dart';
import '../../student_record/presentation/recitation_detail_screen.dart';
import '../../student_record/presentation/record_error_message.dart';
import '../../student_record/presentation/widgets/recitation_rows.dart';
import '../../student_record/presentation/widgets/recitation_text.dart';
import 'children_bloc.dart';
import 'children_refresh.dart';

/// The parent's التسميعات tab: the latest recitations of all their children
/// merged, newest first, each row with the child's name. Tapping one opens
/// its page with the mistakes.
///
/// Reads the [ChildrenBloc] above it.
class GuardianRecitationsScreen extends StatelessWidget {
  const GuardianRecitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final header = ArchedHeader(title: l10n.tabRecitations);
    return BlocBuilder<ChildrenBloc, ChildrenState>(
      builder: (context, state) {
        final mushaf = state.mushaf;
        final loaded = state.entries.any((e) => e.load is ChildLoaded);
        final loading = state.entries.any((e) => e.load is ChildLoading);
        // Named so the cross-fade plays only when the kind of state changes.
        final kind = !loaded && (loading || mushaf == null)
            ? 'loading'
            : !loaded || mushaf == null
            ? 'failed'
            : 'ready';
        Widget content() {
          if (!loaded && (loading || mushaf == null)) {
            return Column(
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
            );
          }
          if (!loaded || mushaf == null) {
            final error = state.entries
                .map((e) => e.load)
                .whereType<ChildFailed>()
                .map((f) => f.error)
                .firstOrNull;
            return Column(
              children: [
                header,
                Expanded(
                  child: FailureView(
                    kind: recordFailureKind(error ?? const RecordUnexpected()),
                    message: recordErrorMessage(
                      l10n,
                      error ?? const RecordUnexpected(),
                    ),
                    onRetry: () => refreshChildren(context),
                  ),
                ),
              ],
            );
          }
          final recitations = state.recitations;
          return RefreshIndicator(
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
                  header,
                  const SizedBox(height: SunbulaSpace.sm),
                  if (recitations.isEmpty)
                    EmptyState(
                      icon: SunbulaIcons.recitations,
                      title: l10n.recordNoRecitations,
                      body: '',
                    )
                  else
                    RecitationRows(
                      rows: [
                        for (final item in recitations)
                          RecitationRow(
                            recitation: item.recitation,
                            title: rangeLine(
                              l10n,
                              mushaf,
                              item.recitation.range,
                            ),
                            detail: l10n.recordJoin(
                              item.studentName,
                              detailLine(l10n, item.recitation),
                            ),
                            onTap: () => pushPage<void>(
                              context,
                              (_) => RecitationDetailScreen(
                                studentId: item.studentId,
                                studentName: item.studentName,
                                recitation: item.recitation,
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          );
        }

        return StateSwitcher(
          kind: kind,
          entrance: kind == 'ready',
          child: content(),
        );
      },
    );
  }
}
