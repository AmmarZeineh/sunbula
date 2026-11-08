import 'auth_error.dart';
import 'profile.dart';

/// The result of signing in, redeeming an invite or loading the account.
sealed class AuthOutcome {
  const AuthOutcome();
}

final class AuthSucceeded extends AuthOutcome {
  const AuthSucceeded(this.profile);

  final Profile profile;
}

final class AuthFailed extends AuthOutcome {
  const AuthFailed(this.error);

  final AuthError error;
}
