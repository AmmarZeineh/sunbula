import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import '../../../class_session/domain/attendance_status.dart';
import '../../../class_session/presentation/class_labels.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/student_record.dart';

/// This month's classes as small squares, oldest first: present emerald, late
/// gold, absent rose, excused rule-gray (m-record.html).
class AttendanceSquares extends StatelessWidget {
  const AttendanceSquares({
    super.key,
    required this.days,
    this.side = 16,
    this.gap = 5,
  });

  final List<AttendanceDay> days;
  final double side;
  final double gap;

  static Color colorOf(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => SunbulaColors.emerald,
    AttendanceStatus.late => SunbulaColors.gold,
    AttendanceStatus.absent => SunbulaColors.rose,
    AttendanceStatus.excused => SunbulaColors.rule,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: [
        for (final day in days)
          Semantics(
            label: attendanceLabel(l10n, day.status),
            child: SizedBox.square(
              dimension: side,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colorOf(day.status),
                  borderRadius: BorderRadius.circular(side * 0.3),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
