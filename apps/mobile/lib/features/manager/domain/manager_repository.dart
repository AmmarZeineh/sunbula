import 'manager_models.dart';

/// Why a manager request failed. Every method of [ManagerRepository] throws
/// one of these.
sealed class ManagerError implements Exception {
  const ManagerError();
}

/// The server could not be reached.
final class ManagerOffline extends ManagerError {
  const ManagerOffline();
}

/// The server refused, with its stable error code.
final class ManagerRefused extends ManagerError {
  const ManagerRefused(this.code);

  final String code;

  @override
  bool operator ==(Object other) =>
      other is ManagerRefused && other.code == code;

  @override
  int get hashCode => Object.hash(ManagerRefused, code);

  @override
  String toString() => 'ManagerRefused($code)';
}

/// Anything else, such as an answer the app could not read.
final class ManagerUnexpected extends ManagerError {
  const ManagerUnexpected();
}

/// A mosque's management, on the server. Nothing here works offline.
abstract interface class ManagerRepository {
  /// [mosqueId]'s circles this month.
  Future<MosqueOverview> overview(String mosqueId);

  /// What needs follow-up in [mosqueId].
  Future<NeedsAttention> attention(String mosqueId);

  /// [mosqueId]'s circles, archived ones included.
  Future<List<Circle>> circles(String mosqueId);

  Future<CircleWithInvite> createCircle(String mosqueId, NewCircle circle);

  /// Renames the circle or changes its days; null leaves one as it is.
  Future<Circle> updateCircle(
    String circleId, {
    String? name,
    List<int>? scheduleDays,
  });

  /// Gives the circle another teacher, invited if new.
  Future<CircleWithInvite> replaceTeacher(
    String circleId, {
    required String phone,
    required String name,
  });

  /// A new invite for the circle's teacher.
  Future<Invite> inviteTeacher(String circleId);

  Future<List<MosqueStudent>> circleStudents(String circleId);

  Future<List<MosqueStudent>> mosqueStudents(String mosqueId);

  /// Adds [student] to [circleId]. The same [idempotencyKey] with the same
  /// student answers the first attempt's student ([StudentReplayed]).
  Future<AddedStudent> addStudent(
    String circleId,
    NewStudent student, {
    required String idempotencyKey,
  });

  /// [studentId]'s guardians.
  Future<List<StudentGuardian>> guardiansOf(String studentId);

  /// A new invite for a guardian of [studentId].
  Future<Invite> inviteGuardian(String studentId, String accountId);

  /// A transfer code for [studentId], replacing any earlier one.
  Future<TransferCode> transferCode(String studentId);

  /// Takes a student of another mosque into [circleId] of [mosqueId].
  Future<MosqueStudent> redeemTransfer(
    String mosqueId, {
    required String code,
    required String circleId,
  });
}
