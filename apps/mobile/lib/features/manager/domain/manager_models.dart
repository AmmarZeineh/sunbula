import '../../../core/domain/local_date.dart';
import '../../class_session/domain/student_gender.dart';

/// A mosque's circles this month, as the manager's home lists them.
final class MosqueOverview {
  MosqueOverview({
    required this.year,
    required this.month,
    required List<CircleSummary> circles,
  }) : circles = List.unmodifiable(circles);

  final int year;

  /// 1 to 12.
  final int month;
  final List<CircleSummary> circles;
}

/// One circle on the manager's home.
final class CircleSummary {
  const CircleSummary({
    required this.circleId,
    required this.name,
    required this.teacherName,
    required this.teacherPhone,
    required this.studentCount,
    required this.attendanceRate,
    required this.pagesRecited,
  });

  final String circleId;
  final String name;

  /// Null until the teacher names their account.
  final String? teacherName;
  final String teacherPhone;
  final int studentCount;

  /// From 0 to 1; null when no class was recorded this month.
  final double? attendanceRate;
  final int pagesRecited;
}

/// What needs the manager's follow-up.
final class NeedsAttention {
  NeedsAttention({
    required List<SilentStudent> silentStudents,
    required List<AbsentStudent> frequentAbsences,
    required List<MissedSession> missedSessions,
  }) : silentStudents = List.unmodifiable(silentStudents),
       frequentAbsences = List.unmodifiable(frequentAbsences),
       missedSessions = List.unmodifiable(missedSessions);

  /// Students who have not recited for a while.
  final List<SilentStudent> silentStudents;

  /// Students absent often.
  final List<AbsentStudent> frequentAbsences;

  /// Class days without attendance.
  final List<MissedSession> missedSessions;

  int get count =>
      silentStudents.length + frequentAbsences.length + missedSessions.length;

  bool get isEmpty => count == 0;
}

final class SilentStudent {
  const SilentStudent({
    required this.studentId,
    required this.name,
    required this.circleName,
    required this.lastRecitationAt,
  });

  final String studentId;
  final String name;
  final String circleName;

  /// Null when the student never recited.
  final DateTime? lastRecitationAt;
}

final class AbsentStudent {
  const AbsentStudent({
    required this.studentId,
    required this.name,
    required this.circleName,
    required this.absences,
  });

  final String studentId;
  final String name;
  final String circleName;
  final int absences;
}

final class MissedSession {
  const MissedSession({
    required this.circleId,
    required this.circleName,
    required this.date,
  });

  final String circleId;
  final String circleName;
  final LocalDate date;
}

/// A circle of the mosque.
final class Circle {
  Circle({
    required this.id,
    required this.name,
    required this.teacherAccountId,
    required this.teacherPhone,
    required this.teacherName,
    required List<int> scheduleDays,
    required this.archived,
  }) : scheduleDays = List.unmodifiable(scheduleDays);

  final String id;
  final String name;
  final String teacherAccountId;
  final String teacherPhone;
  final String? teacherName;

  /// 0 = Sunday to 6 = Saturday.
  final List<int> scheduleDays;
  final bool archived;
}

/// What an invite request answered: a code to send, or nothing because the
/// person has an account already (they sign in with their password).
sealed class Invite {
  const Invite();
}

final class IssuedInvite extends Invite {
  const IssuedInvite({
    required this.code,
    required this.expiresAt,
    required this.whatsappUrl,
    required this.message,
  });

  /// Shown once; the server keeps only its hash.
  final String code;
  final DateTime expiresAt;

  /// A `wa.me` link carrying [message].
  final String whatsappUrl;
  final String message;
}

final class InviteWithheld extends Invite {
  const InviteWithheld();
}

/// A circle just created or given a new teacher, with the teacher's invite.
final class CircleWithInvite {
  const CircleWithInvite({required this.circle, required this.invite});

  final Circle circle;

  /// Null when the teacher did not change.
  final Invite? invite;
}

/// A new circle and its teacher.
final class NewCircle {
  NewCircle({
    required this.name,
    required this.teacherPhone,
    required this.teacherName,
    required List<int> scheduleDays,
  }) : scheduleDays = List.unmodifiable(scheduleDays);

  final String name;
  final String teacherPhone;
  final String teacherName;
  final List<int> scheduleDays;
}

/// A student of the mosque, as its lists show them.
final class MosqueStudent {
  const MosqueStudent({
    required this.id,
    required this.fullName,
    required this.gender,
    required this.active,
    required this.circleId,
  });

  final String id;
  final String fullName;
  final StudentGender? gender;
  final bool active;

  /// Null for a student between circles.
  final String? circleId;
}

/// A guardian typed into the add-student form.
final class NewGuardian {
  const NewGuardian({required this.phone, required this.name});

  final String phone;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is NewGuardian && other.phone == phone && other.name == name;

  @override
  int get hashCode => Object.hash(phone, name);
}

/// A student to add, with 1 to [maxGuardians] guardians.
final class NewStudent {
  NewStudent({
    required this.fullName,
    required this.gender,
    required List<NewGuardian> guardians,
  }) : guardians = List.unmodifiable(guardians);

  static const int maxGuardians = 4;

  final String fullName;
  final StudentGender gender;
  final List<NewGuardian> guardians;

  @override
  bool operator ==(Object other) =>
      other is NewStudent &&
      other.fullName == fullName &&
      other.gender == gender &&
      _sameGuardians(other.guardians, guardians);

  @override
  int get hashCode => Object.hash(fullName, gender, Object.hashAll(guardians));

  static bool _sameGuardians(List<NewGuardian> a, List<NewGuardian> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }
}

/// What adding a student answered.
sealed class AddedStudent {
  const AddedStudent(this.student);

  final MosqueStudent student;
}

/// The student was added now, with each guardian's invite.
final class StudentCreated extends AddedStudent {
  StudentCreated(super.student, List<GuardianInvite> invites)
    : invites = List.unmodifiable(invites);

  final List<GuardianInvite> invites;
}

/// An earlier attempt had added the student already (its answer was lost).
/// The codes were shown only to that attempt: new ones are issued per
/// guardian.
final class StudentReplayed extends AddedStudent {
  StudentReplayed(super.student, List<String> guardianPhones)
    : guardianPhones = List.unmodifiable(guardianPhones);

  final List<String> guardianPhones;
}

/// A guardian of a student just added and what their invite answered.
final class GuardianInvite {
  const GuardianInvite({required this.phone, required this.invite});

  /// E.164.
  final String phone;

  /// Null when the server said nothing about an invite.
  final Invite? invite;
}

/// A guardian of an existing student.
final class StudentGuardian {
  const StudentGuardian({
    required this.accountId,
    required this.phone,
    required this.name,
  });

  final String accountId;
  final String phone;
  final String? name;
}

/// A code that lets another mosque's manager take a student in.
final class TransferCode {
  const TransferCode({required this.code, required this.expiresAt});

  /// Shown once.
  final String code;
  final DateTime expiresAt;
}
