/// Why signing in, redeeming an invite or loading the account failed.
sealed class AuthError {
  const AuthError();
}

/// The server could not be reached.
final class AuthOffline extends AuthError {
  const AuthOffline();
}

/// The server refused, with one of its stable error codes, such as
/// `INVALID_CREDENTIALS` or `INVALID_INVITE`.
final class AuthRefused extends AuthError {
  const AuthRefused(this.code);

  final String code;

  @override
  bool operator ==(Object other) => other is AuthRefused && other.code == code;

  @override
  int get hashCode => Object.hash(AuthRefused, code);

  @override
  String toString() => 'AuthRefused($code)';
}

/// Anything else, such as a response the app could not read.
final class AuthUnexpected extends AuthError {
  const AuthUnexpected();
}

/// The credentials were right, but the account has no role in this app (for
/// example only the platform admin role, or a teacher whose circle was given
/// to someone else).
final class AuthNoRole extends AuthError {
  const AuthNoRole();
}
