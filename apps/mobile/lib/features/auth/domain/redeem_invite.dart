import 'auth_outcome.dart';
import 'auth_repository.dart';
import 'sign_in.dart';

/// Joins by invite: the phone, the code from the invite message and the
/// password the person chooses.
class RedeemInvite {
  const RedeemInvite(this._repository);

  final AuthRepository _repository;

  Future<AuthOutcome> call({
    required String phone,
    required String code,
    required String password,
  }) => _repository
      .redeemInvite(phone: phone, code: code, password: password)
      .then((outcome) => requireAppRole(_repository, outcome));
}
