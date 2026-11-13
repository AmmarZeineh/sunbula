import 'package:flutter/material.dart';

import '../../../core/design/motion/entrance.dart';
import '../../../core/design/motion/sunbula_motion.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/lifted_card.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/design/widgets/section_header.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/class_session.dart';
import '../domain/recitation_grade.dart';
import 'class_labels.dart';
import 'next_student_card.dart';
import 'student_row.dart';

/// Step 2 of the class: the next student lifted over the header, then who has
/// not recited yet and who has.
///
/// [onStartRecitation] opens a student's recitation; null disables the
/// buttons. In an ended class nothing starts: the lifted card says the class
/// has ended instead of offering the next student, who waits with the others
/// under buttons that are off.
///
/// A student who recites leaves one list and fades into the other, the
/// lists changing height smoothly.
class RecitationQueueView extends StatelessWidget {
  const RecitationQueueView({
    super.key,
    required this.session,
    required this.mushaf,
    required this.onStartRecitation,
  });

  final ClassSession session;
  final MushafRepository mushaf;
  final void Function(SessionStudent)? onStartRecitation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ended = session.ended;
    final next = ended ? null : session.next;
    final waiting = [
      for (final s in session.notRecited)
        if (s.id != next?.id) s,
    ];
    final recited = session.recited;
    final onStart = ended ? null : onStartRecitation;
    return Column(
      children: [
        if (ended)
          _Notice(title: l10n.classSessionEnded, detail: l10n.classEndedHint)
        else if (next != null)
          NextStudentCard(
            student: next,
            lastPortion: next.lastRecitation == null
                ? null
                : portionOf(l10n, mushaf, next.lastRecitation!),
            onStart: onStart == null ? null : () => onStart(next),
          )
        else
          _Notice(
            title: session.queue.isEmpty
                ? l10n.classQueueCount(0, formatInt(0))
                : l10n.classAllRecited,
          ),
        AnimatedSize(
          duration: SunbulaMotion.of(context, SunbulaMotion.base),
          curve: SunbulaMotion.standard,
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              if (waiting.isNotEmpty) ...[
                SectionHeader(
                  title: l10n.classNotRecitedYet,
                  trailing: formatInt(waiting.length),
                ),
                StudentRows(
                  rows: [
                    for (final (i, s) in waiting.indexed)
                      EntranceItem(
                        key: ValueKey('waiting-${s.id}'),
                        index: i,
                        fadeWhenLate: true,
                        child: StudentRow(
                          name: s.fullName,
                          detail: RowCaption(
                            s.lastRecitation == null
                                ? ''
                                : l10n.classLastTime(
                                    portionOf(l10n, mushaf, s.lastRecitation!),
                                  ),
                          ),
                          trailing: OutlineButton.compact(
                            label: l10n.classRecite,
                            onPressed: onStart == null
                                ? null
                                : () => onStart(s),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (recited.isNotEmpty) ...[
                SectionHeader(
                  title: l10n.classRecitedToday,
                  trailing: formatInt(recited.length),
                ),
                StudentRows(
                  rows: [
                    for (final (i, s) in recited.indexed)
                      EntranceItem(
                        key: ValueKey('recited-${s.id}'),
                        index: waiting.length + i,
                        fadeWhenLate: true,
                        child: StudentRow(
                          name: s.fullName,
                          detail: RowCaption(
                            portionOf(l10n, mushaf, s.recitedToday.last),
                          ),
                          trailing: _Grade(s.recitedToday.last.grade),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The lifted card when there is no next student to offer: a [title], and a
/// [detail] line under it.
class _Notice extends StatelessWidget {
  const _Notice({required this.title, this.detail});

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    return LiftedCard(
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: SunbulaType.nameLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (detail != null)
              Padding(
                padding: const EdgeInsets.only(top: SunbulaSpace.xxs),
                child: Text(
                  detail,
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.mute,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Grade extends StatelessWidget {
  const _Grade(this.grade);

  final RecitationGrade? grade;

  @override
  Widget build(BuildContext context) {
    final grade = this.grade;
    if (grade == null) {
      return const SizedBox.shrink();
    }
    return Text(
      gradeLabel(AppLocalizations.of(context), grade),
      style: SunbulaType.small.copyWith(
        fontWeight: FontWeight.w500,
        color: SunbulaColors.night,
      ),
      maxLines: 1,
    );
  }
}
