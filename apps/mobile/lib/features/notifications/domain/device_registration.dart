import 'dart:async';

import 'push_ports.dart';

/// Thrown by a [DeviceRegistry] that could not reach the server (offline, a
/// timeout): expected, so it is retried quietly instead of reported.
final class RegistryUnreachable implements Exception {
  const RegistryUnreachable();
}

/// Keeps the backend's record of this phone's push token in step with who
/// is signed in, so a guardian gets their child's notifications here and
/// nobody else's do.
///
/// - A signed-in guardian's account registers the token, once per account
///   and token; a refreshed token registers again. A registration that
///   fails is tried again on [retry] (the app calls it when the connection
///   comes back or the app returns).
/// - Signing out ([signingOut], while the session still works) removes the
///   token from the server, then revokes it at the push service, so even a
///   removal that could not reach the server leaves nothing to deliver to.
/// - A session that ended on its own ([accountChanged] to null with a token
///   registered) can no longer call the server: the token is revoked at the
///   push service.
///
/// Calls run one at a time, in order, so a sign-out never interleaves with a
/// registration.
class DeviceRegistration {
  DeviceRegistration({
    required this._push,
    required this._registry,
    required this._report,
    this._unregisterTimeout = const Duration(seconds: 5),
  });

  final PushMessaging _push;
  final DeviceRegistry _registry;
  final void Function(Object error, StackTrace stack, String context) _report;
  final Duration _unregisterTimeout;

  /// The guardian account notifications are for, or null.
  String? _account;

  /// The token the server has for [_account], or null.
  String? _registered;

  Future<void> _last = Future.value();
  StreamSubscription<String>? _refreshes;

  /// Follows the push service's token changes until [dispose].
  void start() {
    _refreshes ??= _push.tokenRefreshes.listen(
      (token) => _serially(() => _register(token)),
      onError: (Object error, StackTrace stack) =>
          _report(error, stack, 'while following the push token'),
    );
  }

  Future<void> dispose() async {
    await _refreshes?.cancel();
    _refreshes = null;
  }

  /// The account that should get notifications on this phone: the
  /// signed-in account when it is a guardian's, otherwise null.
  Future<void> accountChanged(String? accountId) => _serially(() async {
    if (accountId == _account) {
      if (accountId != null && _registered == null) {
        await _register(null);
      }
      return;
    }
    final previous = _registered;
    _account = accountId;
    _registered = null;
    if (accountId == null) {
      if (previous != null) {
        // The session ended without a sign-out: the server can no longer be
        // told, so the token is revoked where the pushes come from.
        await _revoke();
      }
      return;
    }
    try {
      await _push.requestPermission();
    } catch (error, stack) {
      _report(error, stack, 'while asking to show notifications');
    }
    await _register(null);
  });

  /// Tries again a registration that failed.
  Future<void> retry() => _serially(() async {
    if (_account != null && _registered == null) {
      await _register(null);
    }
  });

  /// Before a sign-out, while the session still works: stops this phone
  /// getting the account's notifications. Never throws, and gives up on the
  /// server after a few seconds, so signing out offline is not held up.
  Future<void> signingOut() => _serially(() async {
    final token = _registered;
    final account = _account;
    _account = null;
    _registered = null;
    if (account == null) {
      return;
    }
    if (token != null) {
      try {
        await _registry.unregister(token).timeout(_unregisterTimeout);
      } on RegistryUnreachable {
        // Revoked below all the same.
      } on TimeoutException {
        // Revoked below all the same.
      } catch (error, stack) {
        _report(error, stack, 'while removing the push token');
      }
    }
    await _revoke();
  });

  /// Registers [token] (or the current one) for [_account], unless it is
  /// registered already.
  Future<void> _register(String? token) async {
    final account = _account;
    if (account == null) {
      return;
    }
    try {
      final current = token ?? await _push.token();
      if (current == null || current == _registered) {
        return;
      }
      await _registry.register(current, _push.platform);
      if (_account == account) {
        _registered = current;
      }
    } on RegistryUnreachable {
      // Tried again on [retry].
    } catch (error, stack) {
      _report(error, stack, 'while registering the push token');
    }
  }

  Future<void> _revoke() async {
    try {
      await _push.deleteToken();
    } catch (error, stack) {
      _report(error, stack, 'while revoking the push token');
    }
  }

  Future<void> _serially(Future<void> Function() action) {
    final run = _last.then((_) => action());
    _last = run.catchError((Object _) {});
    return run;
  }
}
