import 'auth_error.dart';
import 'auth_outcome.dart';
import 'auth_repository.dart';

/// Signs in with a phone number and password.
class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AuthOutcome> call({required String phone, required String password}) =>
      _repository
          .signIn(phone: phone, password: password)
          .then((outcome) => requireAppRole(_repository, outcome));
}

/// [outcome], unless it signed in an account with no role in this app: then
/// the session is dropped and the outcome is [AuthNoRole].
Future<AuthOutcome> requireAppRole(
  AuthRepository repository,
  AuthOutcome outcome,
) async {
  if (outcome case AuthSucceeded(:final profile) when profile.roles.isEmpty) {
    await repository.signOut();
    return const AuthFailed(AuthNoRole());
  }
  return outcome;
}
