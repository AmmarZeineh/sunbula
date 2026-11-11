import 'auth_outcome.dart';
import 'auth_repository.dart';

/// Names the signed-in account, as the account screen's name row does.
class RenameAccount {
  const RenameAccount(this._repository);

  final AuthRepository _repository;

  /// [fullName] trimmed; the server checks its length.
  Future<AuthOutcome> call(String fullName) =>
      _repository.rename(fullName.trim());
}
