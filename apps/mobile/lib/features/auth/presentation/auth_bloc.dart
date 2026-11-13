import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/time/damascus_clock.dart';
import '../../roles/domain/role_set.dart';
import '../domain/auth_error.dart';
import '../domain/auth_outcome.dart';
import '../domain/profile.dart';
import '../domain/redeem_invite.dart';
import '../domain/refresh_profile.dart';
import '../domain/rename_account.dart';
import '../domain/restore_session.dart';
import '../domain/sign_in.dart';
import '../domain/sign_out.dart';
import 'auth_event.dart';
import 'auth_state.dart';

export 'auth_event.dart';
export 'auth_state.dart';

/// The session for the whole app: restoring it at launch, signing in by
/// password or invite, the role in use, and signing out.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this._signIn,
    required this._redeemInvite,
    required this._restoreSession,
    required this._refreshProfile,
    required this._renameAccount,
    required this._signOut,
    required Stream<void> sessionEnded,
    required this._roleCopy,
    required this._clock,
  }) : super(const AuthRestoring()) {
    on<AuthStarted>(_onStarted);
    on<SignInSubmitted>(
      (event, emit) => _submit(
        AuthForm.signIn,
        () => _signIn(phone: event.phone, password: event.password),
        emit,
      ),
    );
    on<InviteSubmitted>(
      (event, emit) => _submit(
        AuthForm.invite,
        () => _redeemInvite(
          phone: event.phone,
          code: event.code,
          password: event.password,
        ),
        emit,
      ),
    );
    on<AuthFailureDismissed>(_onFailureDismissed);
    on<ProfileRefreshRequested>(_onProfileRefreshRequested);
    on<RoleChosen>(_onRoleChosen);
    on<RoleSwitchRequested>(_onRoleSwitchRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<NameChangeRequested>(_onNameChangeRequested);
    on<SessionEnded>((event, emit) {
      // Signed out already, a form's own state (sending, an error) stays.
      if (state is! AuthSignedOut) {
        emit(const AuthSignedOut());
      }
    });
    _sessionEnded = sessionEnded.listen((_) => add(const SessionEnded()));
  }

  final SignIn _signIn;
  final RedeemInvite _redeemInvite;
  final RestoreSession _restoreSession;
  final RefreshProfile _refreshProfile;
  final RenameAccount _renameAccount;
  final SignOut _signOut;
  final RoleCopy _roleCopy;
  final DamascusClock _clock;
  late final StreamSubscription<void> _sessionEnded;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthRestoring());
    final restored = await _restoreSession();
    if (restored == null) {
      emit(const AuthSignedOut());
      return;
    }
    emit(_signedIn(restored.profile));
    if (!restored.saved) {
      return;
    }
    // The saved profile opened the app; now check it with the server.
    _applyRefresh(await _refreshProfile(), emit);
  }

  Future<void> _onProfileRefreshRequested(
    ProfileRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    AuthError? error;
    try {
      if (state case AuthSignedIn(active: null)) {
        final outcome = await _refreshProfile();
        _applyRefresh(outcome, emit);
        if (outcome case AuthFailed(error: final failed)) {
          error = failed;
        }
      }
    } finally {
      event.done?.complete(error);
    }
  }

  /// Applies a profile check with the server while no role is in use (the
  /// chooser, or no role): the fresh roles at once, or, offline, a note that
  /// the saved ones may be out of date. A role already in use is left alone
  /// until the next launch.
  void _applyRefresh(AuthOutcome outcome, Emitter<AuthState> emit) {
    final current = state;
    if (current is! AuthSignedIn || current.active != null) {
      return;
    }
    switch (outcome) {
      case AuthSucceeded(:final profile)
          when current.profile.accountId == profile.accountId:
        emit(current.refreshedAs(_signedIn(profile)));
      case AuthFailed(error: AuthOffline()):
        emit(current.withProfileStale(true));
      case AuthSucceeded() || AuthFailed():
        break;
    }
  }

  Future<void> _submit(
    AuthForm form,
    Future<AuthOutcome> Function() attempt,
    Emitter<AuthState> emit,
  ) async {
    final current = state;
    if (current is! AuthSignedOut || current.submitting != null) {
      return;
    }
    emit(AuthSignedOut(submitting: form));
    switch (await attempt()) {
      case AuthSucceeded(:final profile):
        emit(_signedIn(profile));
      case AuthFailed(:final error):
        emit(AuthSignedOut(failure: (form: form, error: error)));
    }
  }

  /// Signed in on [profile]. With one way in, that is the role in use; with
  /// more, the person chooses each time (owner rule), so none is; with none,
  /// the account has no role in the app.
  AuthSignedIn _signedIn(Profile profile) {
    final roles = RoleSet.of(profile, _roleCopy, today: _clock.today());
    return AuthSignedIn(profile: profile, roles: roles, active: roles.single);
  }

  void _onFailureDismissed(
    AuthFailureDismissed event,
    Emitter<AuthState> emit,
  ) {
    final current = state;
    if (current is AuthSignedOut && current.failure != null) {
      emit(AuthSignedOut(submitting: current.submitting));
    }
  }

  void _onRoleChosen(RoleChosen event, Emitter<AuthState> emit) {
    final current = state;
    if (current is AuthSignedIn &&
        current.roles.entries.contains(event.entry)) {
      emit(current.withActive(event.entry));
    }
  }

  void _onRoleSwitchRequested(
    RoleSwitchRequested event,
    Emitter<AuthState> emit,
  ) {
    final current = state;
    if (current is AuthSignedIn && current.roles.needsChoice) {
      emit(current.withActive(null));
    }
  }

  /// Renames the account; the session keeps its roles and the one in use,
  /// with the new name.
  Future<void> _onNameChangeRequested(
    NameChangeRequested event,
    Emitter<AuthState> emit,
  ) async {
    AuthError? error;
    try {
      if (state is! AuthSignedIn) {
        error = const AuthSessionChanged();
        return;
      }
      switch (await _renameAccount(event.fullName)) {
        case AuthSucceeded(:final profile):
          if (state case final AuthSignedIn signedIn
              when signedIn.profile.accountId == profile.accountId) {
            emit(signedIn.withName(profile.fullName));
          } else {
            error = const AuthSessionChanged();
          }
        case AuthFailed(error: final failed):
          error = failed;
      }
    } finally {
      event.done?.complete(error);
    }
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      if (state is! AuthSignedIn) {
        return;
      }
      switch (await _signOut()) {
        case SignedOut():
          emit(const AuthSignedOut());
        case SignOutBlocked(:final unsent):
          if (state case final AuthSignedIn signedIn) {
            emit(signedIn.withSignOutRefused(unsent));
          }
      }
    } finally {
      event.done?.complete();
    }
  }

  @override
  Future<void> close() async {
    await _sessionEnded.cancel();
    return super.close();
  }
}
