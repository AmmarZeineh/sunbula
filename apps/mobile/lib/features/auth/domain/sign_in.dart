import 'auth_outcome.dart';
import 'auth_repository.dart';

/// Signs in with a phone number and password.
class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AuthOutcome> call({required String phone, required String password}) =>
      _repository.signIn(phone: phone, password: password);
}
