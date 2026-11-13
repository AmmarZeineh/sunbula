import '../../../core/domain/local_date.dart';
import '../../mushaf/domain/ayah_range.dart';
import 'attendance_status.dart';
import 'recitation_grade.dart';
import 'student_gender.dart';

/// One recitation of a student, sent or still on the phone.
final class StudentRecitation {
  const StudentRecitation({
    required this.range,
    required this.pages,
    required this.grade,
    required this.recordedAt,
    required this.unsent,
  });

  /// What was recited, first ayah to last.
  final AyahRange range;

  /// The mushaf pages it covers, in order.
  final List<int> pages;

  /// Null for a grade this app does not know.
  final RecitationGrade? grade;

  /// When it was recorded (UTC).
  final DateTime recordedAt;

  /// Still waiting on the phone to be sent.
  final bool unsent;
}

/// A student of the circle as the class sees them today.
final class SessionStudent {
  const SessionStudent({
    required this.id,
    required this.fullName,
    this.gender,
    this.status,
    this.statusUnsent = false,
    this.lastRecitation,
    this.recitedToday = const [],
  });

  final String id;
  final String fullName;
  final StudentGender? gender;

  /// Today's attendance, or null while not marked.
  final AttendanceStatus? status;

  /// [status] is still waiting on the phone to be sent.
  final bool statusUnsent;

  /// Their latest recitation (today's included), for "last time".
  final StudentRecitation? lastRecitation;

  /// Today's recitations, oldest first.
  final List<StudentRecitation> recitedToday;

  bool get attended => status?.attended ?? false;

  bool get hasRecitedToday => recitedToday.isNotEmpty;
}

/// What "end session" shows (owner): counts, names, pages, sent state.
final class SessionSummary {
  const SessionSummary({
    required this.presentCount,
    required this.recitedCount,
    required this.absentCount,
    required this.notRecited,
    required this.absent,
    required this.pagesToday,
    required this.allSent,
  });

  /// Present or late.
  final int presentCount;

  /// Recited today.
  final int recitedCount;

  /// Absent or excused.
  final int absentCount;

  /// In class but not recited, in roster order.
  final List<SessionStudent> notRecited;

  /// Absent or excused, in roster order.
  final List<SessionStudent> absent;

  /// Pages recited today, each recitation's pages counted.
  final int pagesToday;

  /// Nothing of today's class waits on the phone.
  final bool allSent;
}

/// A circle's class on one day: the roster in its order, each student's
/// attendance and today's recitations (owner rule: two steps, attendance
/// then the recitation queue).
///
/// Once the teacher has [ended] it, attendance and recitation are read-only
/// until it is opened again (owner, 2026-11-13).
final class ClassSession {
  ClassSession({
    required this.circleId,
    required this.date,
    required List<SessionStudent> students,
    this.fetchedAt,
    this.ended = false,
  }) : students = List.unmodifiable(students);

  final String circleId;

  /// The class day (Damascus).
  final LocalDate date;

  /// The circle's students, in roster order.
  final List<SessionStudent> students;

  /// When the roster was last fetched from the server; null if never.
  final DateTime? fetchedAt;

  /// The teacher ended this class on this phone, and has not opened it
  /// again. The server knows nothing of it.
  final bool ended;

  /// This class with [students] and [ended] in place of its own.
  ClassSession copyWith({List<SessionStudent>? students, bool? ended}) =>
      ClassSession(
        circleId: circleId,
        date: date,
        fetchedAt: fetchedAt,
        students: students ?? this.students,
        ended: ended ?? this.ended,
      );

  /// Whether [studentId] may be given [status] now. Nothing changes in an
  /// ended class, and a student who has recited today was in class: they
  /// cannot become absent or excused (late is still present).
  bool canMark(String studentId, AttendanceStatus status) {
    if (ended) {
      return false;
    }
    if (status.attended) {
      return true;
    }
    return !students.any((s) => s.id == studentId && s.hasRecitedToday);
  }

  /// Students whose attendance is marked.
  int get markedCount => students.where((s) => s.status != null).length;

  bool get attendanceComplete => markedCount == students.length;

  /// Present or late, in roster order: the recitation queue.
  List<SessionStudent> get queue => [
    for (final s in students)
      if (s.attended) s,
  ];

  /// In the queue and not recited yet ("لم يسمّعوا بعد").
  List<SessionStudent> get notRecited => [
    for (final s in queue)
      if (!s.hasRecitedToday) s,
  ];

  /// Recited today ("سمّعوا اليوم"), in roster order. A student who recited
  /// and was marked absent afterwards still recited.
  List<SessionStudent> get recited => [
    for (final s in students)
      if (s.hasRecitedToday) s,
  ];

  /// How many students the recitation step counts [recited] out of: the
  /// queue, and anyone who recited without being in it (marked absent
  /// afterwards on another phone, or corrected by the manager). So the
  /// step never reads more recited than there are, and its first number is
  /// the summary's.
  int get recitationTotal =>
      students.where((s) => s.attended || s.hasRecitedToday).length;

  /// The next student to recite: the first in the queue who has not.
  SessionStudent? get next {
    for (final s in queue) {
      if (!s.hasRecitedToday) {
        return s;
      }
    }
    return null;
  }

  /// The end-session card shows as soon as the first student has recited
  /// (owner). An [ended] class shows its own card instead.
  bool get canEnd => students.any((s) => s.hasRecitedToday);

  /// Anything of today's class waits on the phone.
  bool get hasUnsent => students.any(
    (s) => s.statusUnsent || s.recitedToday.any((r) => r.unsent),
  );

  SessionSummary summary() {
    final absent = [
      for (final s in students)
        if (s.status != null && !s.attended) s,
    ];
    return SessionSummary(
      presentCount: queue.length,
      recitedCount: recited.length,
      absentCount: absent.length,
      notRecited: notRecited,
      absent: absent,
      pagesToday: [
        for (final s in students)
          for (final r in s.recitedToday) r.pages.length,
      ].fold(0, (sum, n) => sum + n),
      allSent: !hasUnsent,
    );
  }
}
