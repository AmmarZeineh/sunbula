import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Whether the phone has a network connection, and when that changes.
///
/// A connection is not a promise that the server answers (a mosque's Wi-Fi
/// may have no internet): it only says when sending is worth a try.
abstract interface class ConnectivityWatcher {
  bool get isOnline;

  /// The new value of [isOnline], each time it changes.
  Stream<bool> get changes;
}

/// [ConnectivityWatcher] on the platform's network state.
final class PlatformConnectivityWatcher implements ConnectivityWatcher {
  PlatformConnectivityWatcher([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final StreamController<bool> _changes = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// Online until the platform says otherwise, so nothing is held back
  /// before the first answer.
  bool _online = true;

  @override
  bool get isOnline => _online;

  @override
  Stream<bool> get changes => _changes.stream;

  /// Reads the current state, then follows it.
  Future<void> start() async {
    _subscription ??= _connectivity.onConnectivityChanged.listen(_update);
    _update(await _connectivity.checkConnectivity());
  }

  void _update(List<ConnectivityResult> results) {
    final online = hasConnection(results);
    if (online != _online) {
      _online = online;
      _changes.add(online);
    }
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _changes.close();
  }
}

/// True unless the platform reports no connection at all.
bool hasConnection(List<ConnectivityResult> results) =>
    results.any((result) => result != ConnectivityResult.none);
