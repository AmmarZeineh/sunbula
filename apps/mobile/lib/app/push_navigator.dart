import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/auth/presentation/auth_bloc.dart';
import '../features/notifications/domain/push_target.dart';
import 'router.dart';

/// The location a tapped notification opens.
String pushLocation(PushTarget target) => switch (target) {
  RecitationRecorded(:final studentId, :final recitationId) =>
    AppRoutes.studentRecitation(studentId, recitationId),
  AbsenceRecorded(:final studentId) => AppRoutes.studentAttendance(studentId),
};

/// Opens tapped notifications with [go], once someone is signed in with a
/// role in use.
///
/// A tap that launches the app arrives before the session is restored (and
/// the router would send it to the launch screen and on to the home): it is
/// held until the session is ready, then opened; a guardian who must sign in
/// first lands on it after signing in. A held tap is dropped when a signed-in
/// session ends, so it never opens for the account that signs in next.
class PushNavigator {
  PushNavigator({
    required Stream<PushTarget> taps,
    required StateStreamable<AuthState> auth,
    required this._go,
  }) : _auth = auth,
       _previous = auth.state {
    _subscriptions
      ..add(taps.listen(_tapped))
      ..add(auth.stream.listen(_sessionChanged));
  }

  final StateStreamable<AuthState> _auth;
  final void Function(String location) _go;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  PushTarget? _held;
  AuthState _previous;

  void _tapped(PushTarget target) {
    if (_ready(_auth.state)) {
      _go(pushLocation(target));
    } else {
      _held = target;
    }
  }

  void _sessionChanged(AuthState state) {
    final wasSignedIn = _previous is AuthSignedIn;
    _previous = state;
    final held = _held;
    if (held == null) {
      return;
    }
    if (wasSignedIn && state is AuthSignedOut) {
      _held = null;
    } else if (_ready(state)) {
      _held = null;
      _go(pushLocation(held));
    }
  }

  static bool _ready(AuthState state) =>
      state is AuthSignedIn && state.active != null;

  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
  }
}
