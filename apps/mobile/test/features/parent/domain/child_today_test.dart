import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/parent/domain/child_today.dart';
import 'package:sunbula/features/parent/domain/guardian_recitation.dart';

import '../../student_record/presentation/student_record_fakes.dart';

void main() {
  final dateOf = DamascusClock().dateOf;

  test('recited today comes first, with the newest of today\'s', () {
    final record = omarRecord(
      recitations: [
        recitationOf(id: 'late', at: DateTime.utc(2026, 11, 10, 9)),
        recitationOf(id: 'early', at: DateTime.utc(2026, 11, 10, 6)),
      ],
      attendance: [day(10, AttendanceStatus.absent)],
    );

    final result = childToday(record, today, dateOf);

    expect((result as RecitedToday).recitation.id, 'late');
  });

  test('absent today when the month\'s attendance says so', () {
    final record = omarRecord(
      recitations: [recitationOf(at: DateTime.utc(2026, 11, 7, 7))],
      attendance: [
        day(7, AttendanceStatus.present),
        day(10, AttendanceStatus.absent),
      ],
    );

    expect(childToday(record, today, dateOf), isA<AbsentToday>());
  });

  test('excused or present today is not "absent"', () {
    final record = omarRecord(
      recitations: [recitationOf(at: DateTime.utc(2026, 11, 7, 7))],
      attendance: [day(10, AttendanceStatus.excused)],
    );

    expect(childToday(record, today, dateOf), isA<LastRecitation>());
  });

  test('otherwise the last recitation, or nothing yet', () {
    final record = omarRecord(
      recitations: [recitationOf(id: 'last', at: DateTime.utc(2026, 11, 7, 7))],
      noAttendance: true,
    );
    expect(
      (childToday(record, today, dateOf) as LastRecitation).recitation.id,
      'last',
    );

    final none = omarRecord(recitations: const [], noAttendance: true);
    expect(childToday(none, today, dateOf), isA<NothingYet>());
  });

  test('a recitation near midnight belongs to the Damascus day', () {
    // 21:30Z on the 9th is 00:30 on the 10th in Damascus.
    final record = omarRecord(
      recitations: [recitationOf(at: DateTime.utc(2026, 11, 9, 21, 30))],
    );

    expect(
      childToday(record, LocalDate(2026, 11, 10), dateOf),
      isA<RecitedToday>(),
    );
  });

  test('every child\'s recitations merge, newest first; a history view adds '
      'none', () {
    final merged = mergedRecitations([
      (
        studentId: 'a',
        studentName: 'عمر',
        record: omarRecord(
          recitations: [
            recitationOf(id: 'a1', at: DateTime.utc(2026, 11, 10, 7)),
            recitationOf(id: 'a2', at: DateTime.utc(2026, 11, 3, 7)),
          ],
        ),
      ),
      (
        studentId: 'b',
        studentName: 'سارة',
        record: omarRecord(
          recitations: [
            recitationOf(id: 'b1', at: DateTime.utc(2026, 11, 7, 7)),
          ],
        ),
      ),
    ]);

    expect(merged.map((m) => m.recitation.id), ['a1', 'b1', 'a2']);
    expect(merged[1].studentName, 'سارة');
  });
}
