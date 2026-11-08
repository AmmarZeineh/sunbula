import '../../roles/domain/role_set.dart';
import '../domain/auth_error.dart';
import '../domain/profile.dart';

/// Where the session stands. The router follows it.
sealed class AuthState {
  const AuthState();
}

/// The app just opened and is looking for a stored session.
final class AuthRestoring extends AuthState {
  const AuthRestoring();
}

/// The two ways to start a session.
enum AuthForm { signIn, invite }

/// No session: the sign-in or invite screens.
final class AuthSignedOut extends AuthState {
  const AuthSignedOut({this.submitting, this.failure});

  /// The form being sent, if any.
  final AuthForm? submitting;

  /// Why the last attempt failed, and on which form.
  final ({AuthForm form, AuthError error})? failure;

  bool isSubmitting(AuthForm form) => submitting == form;

  /// The error of the last attempt, when it was made on [form].
  AuthError? errorFor(AuthForm form) =>
      failure?.form == form ? failure?.error : null;
}

/// A session, and the role it is being used in.
final class AuthSignedIn extends AuthState {
  const AuthSignedIn({
    required this.profile,
    required this.roles,
    this.active,
    this.signOutBlockedBy,
  });

  final Profile profile;
  final RoleSet roles;

  /// The role in use; null while the person must choose one.
  final RoleEntry? active;

  /// The unsent records that refused the last sign-out, if it was refused.
  final int? signOutBlockedBy;

  AuthSignedIn withActive(RoleEntry? active) =>
      AuthSignedIn(profile: profile, roles: roles, active: active);

  AuthSignedIn withSignOutBlockedBy(int unsent) => AuthSignedIn(
    profile: profile,
    roles: roles,
    active: active,
    signOutBlockedBy: unsent,
  );
}
