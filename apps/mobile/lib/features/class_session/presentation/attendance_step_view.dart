import 'package:flutter/material.dart';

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
            for (final student in session.students)
              _AttendanceRow(student: student, onMark: onMark),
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
                  complete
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
              onPressed: onAllPresent,
            ),
          ],
        ],
      ),
    );
  }
}

class _AttendanceRow extends StatelessWidget {
  const _AttendanceRow({required this.student, required this.onMark});

  final SessionStudent student;
  final void Function(String studentId, AttendanceStatus status) onMark;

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
            onTap: () => onMark(student.id, AttendanceStatus.present),
          ),
          _StatusButton(
            key: ValueKey('absent-${student.id}'),
            label: l10n.attendanceAbsent,
            selected: status != null && !status.attended,
            color: SunbulaColors.rose,
            onTap: () => onMark(student.id, AttendanceStatus.absent),
          ),
          Semantics(
            button: true,
            label: l10n.classMoreStatuses,
            excludeSemantics: true,
            child: InkResponse(
              key: ValueKey('more-${student.id}'),
              onTap: () => _showMore(context),
              radius: 24,
              child: SizedBox(
                width: 32,
                height: 48,
                child: Center(
                  child: Text(
                    '…',
                    style: SunbulaType.nameLarge.copyWith(
                      color: SunbulaColors.mute,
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
    showModalBottomSheet<void>(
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
                    onMark(student.id, option);
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        attendanceLabel(l10n, option),
                        style: SunbulaType.name.copyWith(
                          color: student.status == option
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
    );
  }
}

/// One of the two big buttons of a row: lit in [color] when it is the
/// student's status.
class _StatusButton extends StatelessWidget {
  const _StatusButton({
    super.key,
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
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
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? color : SunbulaColors.surface,
                borderRadius: BorderRadius.circular(SunbulaRadius.tile),
                border: Border.all(
                  color: selected ? color : SunbulaColors.rule,
                ),
              ),
              child: SizedBox.square(
                dimension: 40,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        label,
                        style: SunbulaType.buttonSmall.copyWith(
                          fontWeight: selected
                              ? FontWeight.w500
                              : FontWeight.w400,
                          color: selected
                              ? SunbulaColors.surface
                              : SunbulaColors.mute,
                        ),
                        maxLines: 1,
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
