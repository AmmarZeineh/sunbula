/// The signed-in account, as `GET /me` describes it, with the roles this app
/// serves (the platform admin works on the web and is left out).
final class Profile {
  const Profile({
    required this.accountId,
    required this.phone,
    required this.fullName,
    required this.roles,
  });

  final String accountId;
  final String phone;

  /// Null until someone names the account.
  final String? fullName;

  final List<AccountRole> roles;
}

/// One thing the account does, at one place.
sealed class AccountRole {
  const AccountRole();
}

/// Manages [mosqueName].
final class ManagerRole extends AccountRole {
  const ManagerRole({
    required this.mosqueId,
    required this.mosqueName,
    this.activeCircleCount,
    this.activeStudentCount,
  });

  final String mosqueId;
  final String mosqueName;

  /// The mosque's active circles; null when unknown (a profile saved by an
  /// older version of the app).
  final int? activeCircleCount;

  /// The mosque's active students; null when unknown.
  final int? activeStudentCount;

  @override
  bool operator ==(Object other) =>
      other is ManagerRole &&
      other.mosqueId == mosqueId &&
      other.mosqueName == mosqueName &&
      other.activeCircleCount == activeCircleCount &&
      other.activeStudentCount == activeStudentCount;

  @override
  int get hashCode => Object.hash(
    ManagerRole,
    mosqueId,
    mosqueName,
    activeCircleCount,
    activeStudentCount,
  );
}

/// Teaches [circleName] in [mosqueName].
final class TeacherRole extends AccountRole {
  const TeacherRole({
    required this.circleId,
    required this.circleName,
    required this.mosqueId,
    required this.mosqueName,
    this.scheduleDays,
  });

  final String circleId;
  final String circleName;
  final String mosqueId;
  final String mosqueName;

  /// The circle's class days, 0 = Sunday to 6 = Saturday; null when unknown
  /// (a profile saved by an older version of the app).
  final List<int>? scheduleDays;

  @override
  bool operator ==(Object other) =>
      other is TeacherRole &&
      other.circleId == circleId &&
      other.circleName == circleName &&
      other.mosqueId == mosqueId &&
      other.mosqueName == mosqueName &&
      _sameDays(other.scheduleDays, scheduleDays);

  @override
  int get hashCode => Object.hash(
    TeacherRole,
    circleId,
    circleName,
    mosqueId,
    mosqueName,
    scheduleDays == null ? null : Object.hashAll(scheduleDays!),
  );
}

bool _sameDays(List<int>? a, List<int>? b) {
  if (a == null || b == null) {
    return a == b;
  }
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

/// A parent of [studentName].
final class GuardianRole extends AccountRole {
  const GuardianRole({
    required this.studentId,
    required this.studentName,
    this.mosqueName,
  });

  final String studentId;
  final String studentName;

  /// The mosque the child attends; null when unknown (a profile saved by an
  /// older version of the app, or a child with no mosque).
  final String? mosqueName;

  @override
  bool operator ==(Object other) =>
      other is GuardianRole &&
      other.studentId == studentId &&
      other.studentName == studentName &&
      other.mosqueName == mosqueName;

  @override
  int get hashCode =>
      Object.hash(GuardianRole, studentId, studentName, mosqueName);
}
