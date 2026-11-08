import 'auth_outcome.dart';
import 'auth_repository.dart';
import 'profile.dart';
import 'sign_in.dart';

/// Picks up the stored session when the app opens.
///
/// The app must open in a mosque without internet, so a saved profile is used
/// at once and refreshed from the server in the background (the refresh shows
/// on the next launch). Only without a saved profile does it wait for the
/// server.
class RestoreSession {
  const RestoreSession(this._repository);

  final AuthRepository _repository;

  /// The signed-in profile, or null when there is no usable session.
  Future<Profile?> call() async {
    if (!await _repository.hasSession()) {
      return null;
    }
    final cached = await _repository.cachedProfile();
    if (cached != null && cached.roles.isNotEmpty) {
      _repository.refreshProfile().ignore();
      return cached;
    }
    final outcome = await requireAppRole(
      _repository,
      await _repository.refreshProfile(),
    );
    return switch (outcome) {
      AuthSucceeded(:final profile) => profile,
      AuthFailed() => null,
    };
  }
}
