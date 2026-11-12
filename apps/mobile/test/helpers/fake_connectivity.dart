import 'dart:async';

import 'package:sunbula/core/sync/connectivity_watcher.dart';

/// A [ConnectivityWatcher] the test switches by hand.
class FakeConnectivity implements ConnectivityWatcher {
  FakeConnectivity({this._online = true});

  bool _online;
  final StreamController<bool> _changes = StreamController<bool>.broadcast();

  @override
  bool get isOnline => _online;

  @override
  Stream<bool> get changes => _changes.stream;

  set online(bool value) {
    if (value != _online) {
      _online = value;
      _changes.add(value);
    }
  }
}
