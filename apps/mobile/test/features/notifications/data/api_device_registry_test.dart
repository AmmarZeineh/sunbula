import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/network/api_failure.dart';
import 'package:sunbula/core/network/dio_factory.dart';
import 'package:sunbula/features/notifications/data/api_device_registry.dart';
import 'package:sunbula/features/notifications/domain/device_registration.dart';
import 'package:sunbula/features/notifications/domain/push_ports.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/memory_token_store.dart';
import 'package:sunbula/core/storage/token_store.dart';

void main() {
  late FakeHttpAdapter adapter;
  late ApiDeviceRegistry registry;
  Object? failWith;

  setUp(() {
    failWith = null;
    adapter = FakeHttpAdapter((request) async {
      if (failWith case final error?) {
        throw error;
      }
      return const FakeReply(204);
    });
    registry = ApiDeviceRegistry(
      createSunbulaApi(
        baseUrl: 'https://api.test',
        tokenStore: MemoryTokenStore(
          const AuthTokens(accessToken: 'a', refreshToken: 'r'),
        ),
        onSessionExpired: () {},
        httpClientAdapter: adapter,
      ),
    );
  });

  test('registers the token with its platform', () async {
    await registry.register('tok:1', DevicePlatform.ios);
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, endsWith('/api/v1/me/devices'));
    expect(request.data, {'token': 'tok:1', 'platform': 'IOS'});
  });

  test('removes the token, escaped in the path', () async {
    await registry.unregister('tok:1/x');
    final request = adapter.requests.single;
    expect(request.method, 'DELETE');
    expect(request.uri.path, '/api/v1/me/devices/tok%3A1%2Fx');
  });

  test('no connection is RegistryUnreachable', () async {
    failWith = const SocketException('offline');
    await expectLater(
      registry.register('t', DevicePlatform.android),
      throwsA(isA<RegistryUnreachable>()),
    );
  });

  test('a refusal is its ApiFailure', () async {
    adapter = FakeHttpAdapter((_) async => FakeReply.error(400, 'BAD'));
    registry = ApiDeviceRegistry(
      createSunbulaApi(
        baseUrl: 'https://api.test',
        tokenStore: MemoryTokenStore(
          const AuthTokens(accessToken: 'a', refreshToken: 'r'),
        ),
        onSessionExpired: () {},
        httpClientAdapter: adapter,
      ),
    );
    await expectLater(registry.unregister('t'), throwsA(isA<ServerFailure>()));
  });
}
