/// Keeps a managed circle's class on the phone, so the manager can record
/// it like its teacher, offline too.
abstract interface class CircleFollowing {
  /// Fetches [circleId] now and keeps it fresh until sign-out. Throws a
  /// `ManagerError` when it cannot.
  Future<void> follow(String circleId);
}
