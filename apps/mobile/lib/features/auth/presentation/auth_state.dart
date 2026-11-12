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
    this.signOutRefusals = 0,
    this.profileStale = false,
  });

  final Profile profile;
  final RoleSet roles;

  /// The role in use; null while the person must choose one.
  final RoleEntry? active;

  /// The unsent records that refused the last sign-out, if it was refused.
  final int? signOutBlockedBy;

  /// How many sign-outs were refused in this session; each refusal is told
  /// once.
  final int signOutRefusals;

  /// The saved profile could not be checked with the server for lack of a
  /// connection; the role chooser says so.
  final bool profileStale;

  /// [active] in use. The refused sign-out hint goes; whether the roles
  /// could be checked with the server stays.
  AuthSignedIn withActive(RoleEntry? active) => AuthSignedIn(
    profile: profile,
    roles: roles,
    active: active,
    signOutRefusals: signOutRefusals,
    profileStale: profileStale,
  );

  /// A sign-out refused because [unsent] records wait to be sent.
  AuthSignedIn withSignOutRefused(int unsent) =>
      _copy(signOutBlockedBy: unsent, signOutRefusals: signOutRefusals + 1);

  AuthSignedIn withProfileStale(bool stale) => _copy(profileStale: stale);

  /// The same session, role and sign-out state, under [fullName].
  AuthSignedIn withName(String? fullName) => AuthSignedIn(
    profile: Profile(
      accountId: profile.accountId,
      phone: profile.phone,
      fullName: fullName,
      roles: profile.roles,
    ),
    roles: roles,
    active: active,
    signOutBlockedBy: signOutBlockedBy,
    signOutRefusals: signOutRefusals,
    profileStale: profileStale,
  );

  /// The same session and choice on a fresh [profile] and [roles]; what the
  /// person was told about sign-out stays.
  AuthSignedIn refreshedAs(AuthSignedIn fresh) => AuthSignedIn(
    profile: fresh.profile,
    roles: fresh.roles,
    active: fresh.active,
    signOutBlockedBy: signOutBlockedBy,
    signOutRefusals: signOutRefusals,
  );

  AuthSignedIn _copy({
    int? signOutBlockedBy,
    int? signOutRefusals,
    bool? profileStale,
  }) => AuthSignedIn(
    profile: profile,
    roles: roles,
    active: active,
    signOutBlockedBy: signOutBlockedBy ?? this.signOutBlockedBy,
    signOutRefusals: signOutRefusals ?? this.signOutRefusals,
    profileStale: profileStale ?? this.profileStale,
  );
}
