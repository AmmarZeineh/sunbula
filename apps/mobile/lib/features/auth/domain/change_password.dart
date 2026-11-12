import 'auth_error.dart';
import 'auth_outcome.dart';
import 'auth_repository.dart';

/// Changes the signed-in account's password; the phone stays signed in.
class ChangePassword {
  const ChangePassword(this._repository);

  final AuthRepository _repository;

  /// Why it failed, or null.
  Future<AuthError?> call({
    required String current,
    required String next,
  }) async =>
      switch (await _repository.changePassword(current: current, next: next)) {
        AuthSucceeded() => null,
        AuthFailed(:final error) => error,
      };
}
