import 'auth_outcome.dart';
import 'auth_repository.dart';
import 'profile.dart';

/// A stored session picked up at launch.
final class RestoredSession {
  const RestoredSession(this.profile, {required this.saved});

  final Profile profile;

  /// The profile is the one saved on the phone, not yet checked with the
  /// server; refresh it with [RefreshProfile].
  final bool saved;
}

/// Picks up the stored session when the app opens.
///
/// The app must open in a mosque without internet, so a saved profile is used
/// at once (the caller refreshes it afterwards). Only without a saved profile
/// does it wait for the server.
///
/// An account whose roles are all gone keeps its session: it may still hold
/// unsent records, and only [SignOut] may end it.
class RestoreSession {
  const RestoreSession(this._repository);

  final AuthRepository _repository;

  /// The session, or null when there is none (or no profile can be had).
  Future<RestoredSession?> call() async {
    if (!await _repository.hasSession()) {
      return null;
    }
    final saved = await _repository.cachedProfile();
    if (saved != null) {
      return RestoredSession(saved, saved: true);
    }
    return switch (await _repository.refreshProfile()) {
      AuthSucceeded(:final profile) => RestoredSession(profile, saved: false),
      AuthFailed() => null,
    };
  }
}
