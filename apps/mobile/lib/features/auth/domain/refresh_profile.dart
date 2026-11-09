import 'auth_outcome.dart';
import 'auth_repository.dart';

/// Loads the account's profile from the server and saves it, for the next
/// launch and for the running session.
class RefreshProfile {
  const RefreshProfile(this._repository);

  final AuthRepository _repository;

  Future<AuthOutcome> call() => _repository.refreshProfile();
}
