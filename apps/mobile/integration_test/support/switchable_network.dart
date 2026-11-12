import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sunbula/core/sync/connectivity_watcher.dart';

/// The phone's network as the journey switches it: while [online] is false
/// the app's connectivity says so and every API request fails as a lost
/// connection, before it leaves the phone.
final class SwitchableNetwork extends Interceptor
    implements ConnectivityWatcher {
  final StreamController<bool> _changes = StreamController<bool>.broadcast();
  bool _online = true;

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

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_online) {
      handler.next(options);
    } else {
      handler.reject(
        DioException.connectionError(
          requestOptions: options,
          reason: 'The journey switched the network off',
        ),
      );
    }
  }
}
