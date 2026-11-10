import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/network/dio_factory.dart';
import 'package:sunbula/core/storage/token_store.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/memory_token_store.dart';

const Map<String, Object?> teacherMe = {
  'accountId': 'acc-1',
  'phone': '+963944123456',
  'fullName': null,
  'roles': [
    {
      'role': 'TEACHER',
      'circleId': 'c-1',
      'circleName': 'حلقة الفجر',
      'mosqueId': 'm-1',
      'mosqueName': 'مسجد النور',
    },
  ],
};

/// The real API's auth flow: `access-1` is expired, `refresh-1` rotates to
/// `access-2`/`refresh-2` exactly once, and `refresh-2` is never expected.
Future<FakeReply> apiServer(RequestOptions request) async {
  if (request.path == '/api/v1/auth/refresh') {
    final body = request.data as Map<String, Object?>;
    if (body['refreshToken'] != 'refresh-1') {
      return FakeReply.error(401, 'REFRESH_REUSED');
    }
    return const FakeReply(200, {
      'accessToken': 'access-2',
      'refreshToken': 'refresh-2',
    });
  }
  if (authorizationOf(request) != 'Bearer access-2') {
    return FakeReply.error(401, 'UNAUTHENTICATED');
  }
  return const FakeReply(200, teacherMe);
}

void main() {
  late FakeHttpAdapter adapter;
  late MemoryTokenStore store;
  late int sessionExpired;
  late SunbulaApi api;

  setUp(() {
    adapter = FakeHttpAdapter(apiServer);
    store = MemoryTokenStore(
      const AuthTokens(accessToken: 'access-1', refreshToken: 'refresh-1'),
    );
    sessionExpired = 0;
    api = createSunbulaApi(
      baseUrl: 'https://api.test',
      tokenStore: store,
      onSessionExpired: () => sessionExpired++,
      httpClientAdapter: adapter,
    );
  });

  test('an expired session is refreshed through POST /auth/refresh, once, '
      'and the calls succeed with the new pair', () async {
    final responses = await Future.wait([
      for (var i = 0; i < 3; i++) api.getMeApi().meControllerMe(),
    ]);

    final refreshes = adapter.requests.where(
      (r) => r.path == '/api/v1/auth/refresh',
    );
    expect(refreshes, hasLength(1));
    expect(authorizationOf(refreshes.single), isNull);
    expect(
      refreshes.single.uri.toString(),
      'https://api.test/api/v1/auth/refresh',
    );
    expect(
      store.tokens,
      const AuthTokens(accessToken: 'access-2', refreshToken: 'refresh-2'),
    );
    expect(sessionExpired, 0);
    for (final response in responses) {
      final role = response.data!.roles.single.oneOf.value;
      expect(role, isA<AdminAccountDtoRolesInnerOneOf2>());
      expect(
        (role as AdminAccountDtoRolesInnerOneOf2).circleName,
        'حلقة الفجر',
      );
    }
  });

  test('a refused refresh ends the session', () async {
    store.tokens = const AuthTokens(
      accessToken: 'access-1',
      refreshToken: 'refresh-0',
    );

    await expectLater(
      api.getMeApi().meControllerMe(),
      throwsA(isA<DioException>()),
    );
    expect(sessionExpired, 1);
    expect(store.tokens, isNull);
  });

  test('each successful call made with the access token is reported, and '
      'no failed one', () async {
    var confirmed = 0;
    api = createSunbulaApi(
      baseUrl: 'https://api.test',
      tokenStore: store,
      onSessionExpired: () => sessionExpired++,
      onAuthenticatedResponse: () => confirmed++,
      httpClientAdapter: adapter,
    );

    await Future.wait([
      for (var i = 0; i < 3; i++) api.getMeApi().meControllerMe(),
    ]);
    expect(confirmed, 3);

    store.tokens = const AuthTokens(
      accessToken: 'access-1',
      refreshToken: 'refresh-0',
    );
    await expectLater(
      api.getMeApi().meControllerMe(),
      throwsA(isA<DioException>()),
    );
    expect(confirmed, 3);
  });

  test('the client carries none of the generated auth interceptors', () {
    expect(api.dio.interceptors.whereType<BearerAuthInterceptor>(), isEmpty);
    expect(api.dio.options.baseUrl, 'https://api.test');
  });
}
