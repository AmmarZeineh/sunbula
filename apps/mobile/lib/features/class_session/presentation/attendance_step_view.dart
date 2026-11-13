import 'package:flutter/material.dart';

import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/motion/animated_text_style.dart';
import '../../../core/design/motion/entrance.dart';
import '../../../core/design/motion/sunbula_motion.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/lifted_card.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/design/widgets/section_header.dart';
import '../../../core/format/arabic_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/attendance_status.dart';
import '../domain/class_session.dart';
import 'class_labels.dart';
import 'student_row.dart';

/// Step 1 of the class: a lifted card with the prompt (and the "all present"
/// shortcut), then every student with two big buttons, present and absent,
/// and a "…" for late and excused.
///
/// In an ended class it is read-only: every control is off, and visibly so,
/// while each student's status still reads. While the class is open, a
/// student who has recited today cannot be marked absent or excused: those
/// two look off, and a tap on them says why.
class AttendanceStepView extends StatelessWidget {
  const AttendanceStepView({
    super.key,
    required this.session,
    required this.onMark,
    required this.onAllPresent,
  });

  final ClassSession session;
  final void Function(String studentId, AttendanceStatus status) onMark;
  final VoidCallback onAllPresent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        _StatusCard(session: session, onAllPresent: onAllPresent),
        SectionHeader(
          title: l10n.classStudentsSection,
          trailing: formatInt(session.students.length),
        ),
        StudentRows(
          rows: [
            for (final (i, student) in session.students.indexed)
              EntranceItem(
                key: ValueKey(student.id),
                index: i,
                child: _AttendanceRow(
                  student: student,
                  readOnly: session.ended,
                  onMark: onMark,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.session, required this.onAllPresent});

  final ClassSession session;
  final VoidCallback onAllPresent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final complete = session.attendanceComplete;
    final present = session.queue.length;
    final absent = session.markedCount - present;
    final left = session.students.length - session.markedCount;
    return LiftedCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  complete
                      ? l10n.classPresentAbsent(
                          l10n.classPresentCount(present, formatInt(present)),
                          l10n.classAbsentCount(absent, formatInt(absent)),
                        )
                      : l10n.classStudentsLeft(left, formatInt(left)),
                  style: SunbulaType.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  session.ended
                      ? l10n.classEndedAttendanceHint
                      : complete
                      ? l10n.classAttendanceComplete
                      : l10n.classMarkEachStudent,
                  style: SunbulaType.label.copyWith(color: SunbulaColors.mute),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!complete) ...[
            const SizedBox(width: SunbulaSpace.md),
            OutlineButton.compact(
              label: l10n.classAllPresent,
              onPressed: session.ended ? null : onAllPresent,
            ),
          ],
        ],
      ),
    );
  }
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({
    required this.student,
    required this.readOnly,
    required this.onMark,
  });

  final SessionStudent student;

  /// The class is ended: nothing can be marked.
  final bool readOnly;
  final void Function(String studentId, AttendanceStatus status) onMark;

  /// They recited today, so they were in class: not absent, not excused.
  bool get _mustAttend => student.hasRecitedToday;

  void _explainRecited(BuildContext context) => SunbulaSnackbar.show(
    context,
    title: AppLocalizations.of(context).classRecitedCannotBeAbsent,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = student.status;
    return StudentRow(
      name: student.fullName,
      detail: switch (status) {
        null => RowCaption(l10n.classUnmarked, color: SunbulaColors.emerald),
        AttendanceStatus.late => Row(
          children: [
            Flexible(
              child: RowCaption(
                attendanceLabel(l10n, AttendanceStatus.present),
              ),
            ),
            const SizedBox(width: 6),
            _LateChip(attendanceLabel(l10n, status)),
          ],
        ),
        _ => RowCaption(attendanceLabel(l10n, status)),
      },
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StatusButton(
            key: ValueKey('present-${student.id}'),
            label: l10n.attendancePresent,
            selected: status?.attended ?? false,
            color: SunbulaColors.emerald,
            enabled: !readOnly,
            onTap: readOnly
                ? null
                : () => onMark(student.id, AttendanceStatus.present),
          ),
          _StatusButton(
            key: ValueKey('absent-${student.id}'),
            label: l10n.attendanceAbsent,
            selected: status != null && !status.attended,
            color: SunbulaColors.rose,
            enabled: !readOnly && !_mustAttend,
            onTap: readOnly
                ? null
                : _mustAttend
                ? () => _explainRecited(context)
                : () => onMark(student.id, AttendanceStatus.absent),
          ),
          Semantics(
            button: true,
            enabled: !readOnly,
            label: l10n.classMoreStatuses,
            excludeSemantics: true,
            child: InkResponse(
              key: ValueKey('more-${student.id}'),
              onTap: readOnly ? null : () => _showMore(context),
              radius: 24,
              child: SizedBox(
                width: 32,
                height: 48,
                child: Center(
                  child: Text(
                    '…',
                    style: SunbulaType.nameLarge.copyWith(
                      color: readOnly ? SunbulaColors.rule : SunbulaColors.mute,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showMore(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    openOnce(
      context,
      () => showModalBottomSheet<void>(
        context: context,
        backgroundColor: SunbulaColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(SunbulaRadius.sheet),
          ),
        ),
        builder: (sheetContext) => SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SunbulaSpace.xl,
              SunbulaSpace.lg,
              SunbulaSpace.xl,
              SunbulaSpace.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  student.fullName,
                  style: SunbulaType.cardTitle.copyWith(
                    color: SunbulaColors.night,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: SunbulaSpace.sm),
                for (final option in const [
                  AttendanceStatus.late,
                  AttendanceStatus.excused,
                ])
                  InkWell(
                    key: ValueKey('${option.name}-${student.id}'),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      if (_mustAttend && !option.attended) {
                        _explainRecited(context);
                      } else {
                        onMark(student.id, option);
                      }
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          attendanceLabel(l10n, option),
                          style: SunbulaType.name.copyWith(
                            color: _mustAttend && !option.attended
                                ? SunbulaColors.hint
                                : student.status == option
                                ? SunbulaColors.emerald
                                : SunbulaColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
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

/// One of the two big buttons of a row: lit in [color] when it is the
/// student's status, the fill and the label changing color as it is chosen.
///
/// Not [enabled], it is drawn off: paler when it is the status, so the
/// status still reads, and faint when it is not. [onTap] may still be set
/// then, to say why.
class _StatusButton extends StatelessWidget {
  const _StatusButton({
    super.key,
    required this.label,
    required this.selected,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final duration = SunbulaMotion.of(context, SunbulaMotion.fast);
    final fill = !selected
        ? SunbulaColors.surface
        : enabled
        ? color
        : Color.alphaBlend(
            color.withValues(alpha: 0.55),
            SunbulaColors.surface,
          );
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
        child: SizedBox(
          width: 45,
          height: 48,
          child: Center(
            // The box is 40 wide whatever the border: an animated container
            // would add the border's width to its child's size.
            child: SizedBox.square(
              dimension: 40,
              child: AnimatedContainer(
                duration: duration,
                curve: SunbulaMotion.enter,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(SunbulaRadius.tile),
                  border: Border.all(
                    color: selected ? fill : SunbulaColors.rule,
                  ),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: AnimatedTextStyle(
                        style: SunbulaType.buttonSmall.copyWith(
                          fontWeight: selected
                              ? FontWeight.w500
                              : FontWeight.w400,
                          color: selected
                              ? SunbulaColors.surface
                              : enabled
                              ? SunbulaColors.mute
                              : SunbulaColors.hint,
                        ),
                        maxLines: 1,
                        child: Text(label),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LateChip extends StatelessWidget {
  const _LateChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.goldPale,
        borderRadius: BorderRadius.circular(SunbulaRadius.pill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text(
          label,
          style: SunbulaType.tab.copyWith(color: SunbulaColors.night),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
