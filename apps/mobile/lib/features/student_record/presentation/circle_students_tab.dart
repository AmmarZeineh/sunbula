import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/shimmer_layouts.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/entrance.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/design/widgets/monogram_avatar.dart';
import '../../../l10n/app_localizations.dart';
import '../../class_session/domain/class_session_repository.dart';
import 'circle_students_bloc.dart';

/// The teacher's الطلاب tab: the circle's students, one row each, from what
/// the phone holds (works offline). Tapping one calls [onOpenStudent].
///
/// [bloc] is for tests; the app builds its own.
class CircleStudentsTab extends StatelessWidget {
  const CircleStudentsTab({
    super.key,
    required this.circleId,
    required this.circleName,
    required this.onOpenStudent,
    this.bloc,
  });

  final String circleId;
  final String circleName;

  /// Opens a student's record, given their id and name.
  final void Function(String studentId, String studentName) onOpenStudent;

  final CircleStudentsBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _View(circleName: circleName, onOpenStudent: onOpenStudent);
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) => CircleStudentsBloc(
        repository: sl<ClassSessionRepository>(),
        circleId: circleId,
      )..add(const CircleStudentsStarted()),
      child: view,
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.circleName, required this.onOpenStudent});

  final String circleName;
  final void Function(String studentId, String studentName) onOpenStudent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final header = ArchedHeader(title: l10n.tabStudents, subtitle: circleName);
    return BlocBuilder<CircleStudentsBloc, CircleStudentsState>(
      builder: (context, state) => StateSwitcher(
        kind: state.runtimeType,
        entrance: state is CircleStudentsReady,
        child: switch (state) {
          CircleStudentsLoading() => Column(
            children: [
              header,
              const Expanded(
                child: Shimmer(
                  child: SingleChildScrollView(
                    physics: NeverScrollableScrollPhysics(),
                    child: ShimmerRows(),
                  ),
                ),
              ),
            ],
          ),
          CircleStudentsUnavailable() => ListView(
            padding: EdgeInsets.zero,
            children: [
              header,
              EmptyState(
                icon: SunbulaIcons.circle,
                title: l10n.classNoRoster,
                body: '',
              ),
            ],
          ),
          CircleStudentsReady(:final students) when students.isEmpty =>
            ListView(
              padding: EdgeInsets.zero,
              children: [
                header,
                EmptyState(
                  icon: SunbulaIcons.circle,
                  title: l10n.classNoStudents,
                  body: '',
                ),
              ],
            ),
          CircleStudentsReady(:final students) => ListView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
            ),
            children: [
              header,
              const SizedBox(height: SunbulaSpace.sm),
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
                        child: Semantics(
                          button: true,
                          child: InkWell(
                            onTap: () => openOnce(
                              context,
                              () => onOpenStudent(student.id, student.fullName),
                            ),
                            borderRadius: BorderRadius.circular(
                              SunbulaRadius.tile,
                            ),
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
                                      child: Text(
                                        student.fullName,
                                        style: SunbulaType.name.copyWith(
                                          color: SunbulaColors.ink,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const Icon(
                                      SunbulaIcons.forward,
                                      size: 14,
                                      color: SunbulaColors.mute,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        },
      ),
    );
  }
}
