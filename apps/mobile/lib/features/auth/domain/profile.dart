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
  const ManagerRole({required this.mosqueId, required this.mosqueName});

  final String mosqueId;
  final String mosqueName;

  @override
  bool operator ==(Object other) =>
      other is ManagerRole &&
      other.mosqueId == mosqueId &&
      other.mosqueName == mosqueName;

  @override
  int get hashCode => Object.hash(ManagerRole, mosqueId, mosqueName);
}

/// Teaches [circleName] in [mosqueName].
final class TeacherRole extends AccountRole {
  const TeacherRole({
    required this.circleId,
    required this.circleName,
    required this.mosqueId,
    required this.mosqueName,
  });

  final String circleId;
  final String circleName;
  final String mosqueId;
  final String mosqueName;

  @override
  bool operator ==(Object other) =>
      other is TeacherRole &&
      other.circleId == circleId &&
      other.circleName == circleName &&
      other.mosqueId == mosqueId &&
      other.mosqueName == mosqueName;

  @override
  int get hashCode =>
      Object.hash(TeacherRole, circleId, circleName, mosqueId, mosqueName);
}

/// A parent of [studentName].
final class GuardianRole extends AccountRole {
  const GuardianRole({required this.studentId, required this.studentName});

  final String studentId;
  final String studentName;

  @override
  bool operator ==(Object other) =>
      other is GuardianRole &&
      other.studentId == studentId &&
      other.studentName == studentName;

  @override
  int get hashCode => Object.hash(GuardianRole, studentId, studentName);
}
