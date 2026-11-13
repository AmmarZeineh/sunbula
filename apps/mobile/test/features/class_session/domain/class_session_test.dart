import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';

StudentRecitation recited({
  List<int> pages = const [582],
  bool unsent = false,
}) => StudentRecitation(
  range: AyahRange(const AyahRef(78, 1), const AyahRef(78, 16)),
  pages: pages,
  grade: RecitationGrade.excellent,
  recordedAt: DateTime.utc(2026, 11, 10, 7),
  unsent: unsent,
);

SessionStudent student(
  String id, [
  AttendanceStatus? status,
  List<StudentRecitation> today = const [],
]) => SessionStudent(
  id: id,
  fullName: 'طالب $id',
  status: status,
  recitedToday: today,
);

ClassSession sessionOf(List<SessionStudent> students) => ClassSession(
  circleId: 'circle-1',
  date: LocalDate(2026, 11, 10),
  students: students,
);

void main() {
  test('only present and late students enter the queue, in roster order', () {
    final session = sessionOf([
      student('a', AttendanceStatus.absent),
      student('b', AttendanceStatus.late),
      student('c'),
      student('d', AttendanceStatus.excused),
      student('e', AttendanceStatus.present),
    ]);

    expect([for (final s in session.queue) s.id], ['b', 'e']);
    expect(session.next?.id, 'b');
    expect(session.markedCount, 4);
    expect(session.attendanceComplete, isFalse);
  });

  test('next is the first in the queue who has not recited', () {
    final session = sessionOf([
      student('a', AttendanceStatus.present, [recited()]),
      student('b', AttendanceStatus.present),
      student('c', AttendanceStatus.present),
    ]);

    expect(session.next?.id, 'b');
    expect([for (final s in session.notRecited) s.id], ['b', 'c']);
    expect([for (final s in session.recited) s.id], ['a']);
  });

  test('end is offered as soon as the first student has recited', () {
    final before = sessionOf([
      student('a', AttendanceStatus.present),
      student('b', AttendanceStatus.present),
    ]);
    final after = sessionOf([
      student('a', AttendanceStatus.present, [recited()]),
      student('b', AttendanceStatus.present),
    ]);

    expect(before.canEnd, isFalse);
    expect(after.canEnd, isTrue);
  });

  test('summary counts match', () {
    final session = sessionOf([
      student('a', AttendanceStatus.present, [
        recited(pages: [582, 583]),
      ]),
      student('b', AttendanceStatus.late, [recited()]),
      student('c', AttendanceStatus.present),
      student('d', AttendanceStatus.absent),
      student('e', AttendanceStatus.excused),
      student('f'),
    ]);

    final summary = session.summary();

    expect(summary.presentCount, 3);
    expect(summary.recitedCount, 2);
    expect(summary.absentCount, 2);
    expect([for (final s in summary.notRecited) s.id], ['c']);
    expect([for (final s in summary.absent) s.id], ['d', 'e']);
    expect(summary.pagesToday, 3);
    expect(summary.allSent, isTrue);
  });

  test('summary is not sent while a record waits on the phone', () {
    final queuedRecitation = sessionOf([
      student('a', AttendanceStatus.present, [recited(unsent: true)]),
    ]);
    final queuedStatus = sessionOf([
      const SessionStudent(
        id: 'a',
        fullName: 'a',
        status: AttendanceStatus.present,
        statusUnsent: true,
      ),
    ]);

    expect(queuedRecitation.summary().allSent, isFalse);
    expect(queuedStatus.summary().allSent, isFalse);
  });

  test('a student who recited and was then marked absent still recited', () {
    final session = sessionOf([
      student('a', AttendanceStatus.absent, [recited()]),
    ]);

    expect(session.queue, isEmpty);
    expect(session.recited.single.id, 'a');
    expect(session.canEnd, isTrue);
  });

  test('the recitation step counts recited out of everyone who took part', () {
    final session = sessionOf([
      student('a', AttendanceStatus.present, [recited()]),
      student('b', AttendanceStatus.late),
      // Recited, then marked absent on another phone.
      student('c', AttendanceStatus.absent, [recited()]),
      student('d', AttendanceStatus.absent),
      student('e'),
    ]);

    expect(session.queue, hasLength(2));
    expect(session.recited, hasLength(2));
    expect(session.recitationTotal, 3);
    expect(session.summary().recitedCount, session.recited.length);
  });

  group('what may be marked', () {
    test('anything while open, for a student who has not recited', () {
      final session = sessionOf([student('a', AttendanceStatus.present)]);

      for (final status in AttendanceStatus.values) {
        expect(session.canMark('a', status), isTrue, reason: status.name);
      }
    });

    test('a student who recited today cannot be absent or excused', () {
      final session = sessionOf([
        student('a', AttendanceStatus.present, [recited()]),
      ]);

      expect(session.canMark('a', AttendanceStatus.absent), isFalse);
      expect(session.canMark('a', AttendanceStatus.excused), isFalse);
      expect(session.canMark('a', AttendanceStatus.late), isTrue);
      expect(session.canMark('a', AttendanceStatus.present), isTrue);
    });

    test('nothing once the class is ended', () {
      final session = sessionOf([
        student('a', AttendanceStatus.present),
      ]).copyWith(ended: true);

      for (final status in AttendanceStatus.values) {
        expect(session.canMark('a', status), isFalse, reason: status.name);
      }
    });
  });

  test('copyWith keeps the day and changes only what is given', () {
    final session = sessionOf([student('a', AttendanceStatus.present)]);

    final ended = session.copyWith(ended: true);

    expect(ended.ended, isTrue);
    expect(ended.date, session.date);
    expect(ended.circleId, session.circleId);
    expect(ended.students.single.id, 'a');
    expect(ended.copyWith(students: const []).ended, isTrue);
  });
}
