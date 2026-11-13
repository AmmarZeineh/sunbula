import 'dart:async';

import '../../roles/domain/role_set.dart';
import '../domain/auth_error.dart';

/// What happens to the session: the person's actions and the server's.
sealed class AuthEvent {
  const AuthEvent();
}

/// The app opened: pick up the stored session.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class SignInSubmitted extends AuthEvent {
  const SignInSubmitted({required this.phone, required this.password});

  /// As typed; the server normalizes it.
  final String phone;
  final String password;
}

final class InviteSubmitted extends AuthEvent {
  const InviteSubmitted({
    required this.phone,
    required this.code,
    required this.password,
  });

  final String phone;
  final String code;
  final String password;
}

/// A form was opened or edited: an error from an earlier attempt goes.
final class AuthFailureDismissed extends AuthEvent {
  const AuthFailureDismissed();
}

/// "تحديث" on the role chooser: check the saved profile with the server
/// again. [done] completes once the attempt is over, with why it failed, or
/// null.
final class ProfileRefreshRequested extends AuthEvent {
  const ProfileRefreshRequested({this.done});

  final Completer<AuthError?>? done;
}

/// The account screen's name: rename the account [fullName]. [done]
/// completes once the attempt is over, with why it failed, or null.
final class NameChangeRequested extends AuthEvent {
  const NameChangeRequested(this.fullName, {this.done});

  final String fullName;
  final Completer<AuthError?>? done;
}

/// The person picked [entry] on the role chooser.
final class RoleChosen extends AuthEvent {
  const RoleChosen(this.entry);

  final RoleEntry entry;
}

/// Back to the role chooser, from the account tab.
final class RoleSwitchRequested extends AuthEvent {
  const RoleSwitchRequested();
}

/// Sign out. [done] completes once the attempt is over: signed out, or
/// refused because records are unsent (the state then says so).
final class SignOutRequested extends AuthEvent {
  const SignOutRequested({this.done});

  final Completer<void>? done;
}

/// The server ended the session (the refresh was refused).
final class SessionEnded extends AuthEvent {
  const SessionEnded();
}
