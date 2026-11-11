import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/notifications/domain/device_registration.dart';
import 'package:sunbula/features/notifications/domain/push_ports.dart';

class FakePush implements PushMessaging {
  String? current = 'token-1';
  int permissionRequests = 0;
  int deleted = 0;
  final StreamController<String> refreshes = StreamController<String>();

  @override
  DevicePlatform get platform => DevicePlatform.android;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return true;
  }

  @override
  Future<String?> token() async => current;

  @override
  Stream<String> get tokenRefreshes => refreshes.stream;

  @override
  Future<void> deleteToken() async {
    deleted++;
    current = 'token-after-delete-$deleted';
  }

  @override
  Future<Map<String, Object?>?> launchData() async => null;

  @override
  Stream<Map<String, Object?>> get tapped => const Stream.empty();
}

class FakeRegistry implements DeviceRegistry {
  final List<String> calls = [];

  /// Thrown by the next call, once.
  Object? failNext;

  /// Completes the next unregister; null answers at once.
  Completer<void>? hangUnregister;

  @override
  Future<void> register(String token, DevicePlatform platform) async {
    _maybeFail();
    calls.add('register $token ${platform.wireName}');
  }

  @override
  Future<void> unregister(String token) async {
    _maybeFail();
    calls.add('unregister $token');
    await hangUnregister?.future;
  }

  void _maybeFail() {
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
  }
}

void main() {
  late FakePush push;
  late FakeRegistry registry;
  late List<String> reported;
  late DeviceRegistration registration;

  setUp(() {
    push = FakePush();
    registry = FakeRegistry();
    reported = [];
    registration = DeviceRegistration(
      push: push,
      registry: registry,
      report: (error, stack, context) => reported.add(context),
      unregisterTimeout: const Duration(milliseconds: 50),
    )..start();
  });
  tearDown(() => registration.dispose());

  test('device token registered once per token', () async {
    await registration.accountChanged('guardian-1');
    await registration.accountChanged('guardian-1');
    await registration.retry();
    expect(registry.calls, ['register token-1 ANDROID']);
    expect(push.permissionRequests, 1);

    push.refreshes.add('token-2');
    await pumpEventQueue();
    await registration.retry();
    expect(registry.calls, [
      'register token-1 ANDROID',
      'register token-2 ANDROID',
    ]);
    expect(reported, isEmpty);
  });

  test('nothing registers without a guardian signed in', () async {
    await registration.accountChanged(null);
    push.refreshes.add('token-2');
    await pumpEventQueue();
    await registration.retry();
    expect(registry.calls, isEmpty);
    expect(push.permissionRequests, 0);
  });

  test('an offline registration is retried quietly', () async {
    registry.failNext = const RegistryUnreachable();
    await registration.accountChanged('guardian-1');
    expect(registry.calls, isEmpty);
    expect(reported, isEmpty);

    await registration.retry();
    expect(registry.calls, ['register token-1 ANDROID']);
  });

  test('another failure is reported and retried', () async {
    registry.failNext = StateError('500');
    await registration.accountChanged('guardian-1');
    expect(reported, ['while registering the push token']);

    await registration.retry();
    expect(registry.calls, ['register token-1 ANDROID']);
  });

  test('no token yet registers when the service gives one', () async {
    push.current = null;
    await registration.accountChanged('guardian-1');
    expect(registry.calls, isEmpty);

    push.refreshes.add('token-9');
    await pumpEventQueue();
    expect(registry.calls, ['register token-9 ANDROID']);
  });

  test('sign-out deletes token', () async {
    await registration.accountChanged('guardian-1');
    await registration.signingOut();

    expect(registry.calls, ['register token-1 ANDROID', 'unregister token-1']);
    expect(push.deleted, 1, reason: 'revoked at the push service too');

    // The state that follows the sign-out changes nothing more.
    await registration.accountChanged(null);
    expect(push.deleted, 1);
  });

  test('signing out offline still revokes the token, without delay', () async {
    await registration.accountChanged('guardian-1');
    registry.failNext = const RegistryUnreachable();
    await registration.signingOut();

    expect(push.deleted, 1);
    expect(reported, isEmpty);
  });

  test('a server that does not answer does not hold up the sign-out', () async {
    await registration.accountChanged('guardian-1');
    registry.hangUnregister = Completer<void>();
    await registration.signingOut();

    expect(push.deleted, 1);
  });

  test('a session that ended on its own revokes the token', () async {
    await registration.accountChanged('guardian-1');
    await registration.accountChanged(null);

    expect(registry.calls, ['register token-1 ANDROID']);
    expect(push.deleted, 1);
  });

  test('a new guardian after a sign-out registers the new token', () async {
    await registration.accountChanged('guardian-1');
    await registration.signingOut();
    await registration.accountChanged('guardian-2');

    expect(registry.calls.last, 'register token-after-delete-1 ANDROID');
  });

  test('signing out with no guardian signed in does nothing', () async {
    await registration.signingOut();
    expect(registry.calls, isEmpty);
    expect(push.deleted, 0);
  });

  test('a sign-out waits for a registration under way', () async {
    final first = registration.accountChanged('guardian-1');
    final out = registration.signingOut();
    await Future.wait([first, out]);

    expect(registry.calls, ['register token-1 ANDROID', 'unregister token-1']);
  });
}
