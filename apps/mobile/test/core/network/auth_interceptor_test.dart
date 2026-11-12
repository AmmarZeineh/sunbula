import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/network/auth_interceptor.dart';
import 'package:sunbula/core/storage/token_store.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/memory_token_store.dart';

const AuthTokens oldTokens = AuthTokens(
  accessToken: 'access-old',
  refreshToken: 'refresh-old',
);
const AuthTokens newTokens = AuthTokens(
  accessToken: 'access-new',
  refreshToken: 'refresh-new',
);

/// A fake API: secured routes accept only `Bearer access-new`; anything else
/// is 401 UNAUTHENTICATED, like an expired access token.
Future<FakeReply> acceptsOnlyNewToken(RequestOptions request) async {
  if (authorizationOf(request) == 'Bearer ${newTokens.accessToken}') {
    return const FakeReply(200, {'path': 'ok'});
  }
  return FakeReply.error(401, 'UNAUTHENTICATED');
}

class Harness {
  Harness({
    AuthTokens? stored = oldTokens,
    Future<FakeReply> Function(RequestOptions) server = acceptsOnlyNewToken,
    Future<AuthTokens> Function(String refreshToken)? refresh,
  }) : store = MemoryTokenStore(stored, log: log),
       adapter = FakeHttpAdapter(server) {
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter;
    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        tokenStore: store,
        refresh: (refreshToken) {
          refreshCalls.add(refreshToken);
          log.add('refresh $refreshToken');
          return (refresh ?? (_) async => newTokens)(refreshToken);
        },
        onSessionExpired: () {
          sessionExpiredCalls++;
          log.add('sessionExpired');
        },
      ),
    );
  }

  static final List<String> log = [];

  final MemoryTokenStore store;
  final FakeHttpAdapter adapter;
  late final Dio dio;
  final List<String> refreshCalls = [];
  int sessionExpiredCalls = 0;

  Future<Response<Object?>> getSecured([String path = '/api/v1/me']) =>
      dio.get<Object?>(path, options: Options(extra: bearerSecured));
}

DioException refreshRejected(int status, String code) {
  final request = RequestOptions(path: '/api/v1/auth/refresh');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(
      requestOptions: request,
      statusCode: status,
      data: {
        'error': {'code': code, 'message': code},
      },
    ),
  );
}

Matcher failsWithStatus(int status) => throwsA(
  isA<DioException>().having((e) => e.response?.statusCode, 'status', status),
);

void main() {
  setUp(Harness.log.clear);

  group('attaching the token', () {
    test('a secured route gets the stored access token', () async {
      final h = Harness(stored: newTokens);

      await h.getSecured();

      expect(authorizationOf(h.adapter.requests.single), 'Bearer access-new');
    });

    test('a public route is sent without a token', () async {
      final h = Harness(
        stored: newTokens,
        server: (_) async => const FakeReply(200),
      );

      await h.dio.post<Object?>('/api/v1/auth/login');

      expect(authorizationOf(h.adapter.requests.single), isNull);
    });

    test('signed out, a secured route is sent without a token', () async {
      final h = Harness(stored: null);

      await expectLater(h.getSecured(), failsWithStatus(401));
      expect(authorizationOf(h.adapter.requests.single), isNull);
      expect(h.refreshCalls, isEmpty);
    });
  });

  group('refreshing on 401', () {
    test('an expired access token is refreshed and the call retried', () async {
      final h = Harness();

      final response = await h.getSecured();

      expect(response.statusCode, 200);
      expect(h.refreshCalls, ['refresh-old']);
      expect(
        [for (final r in h.adapter.requests) authorizationOf(r)],
        ['Bearer access-old', 'Bearer access-new'],
      );
    });

    test('concurrent 401s trigger exactly one refresh', () async {
      final refreshDone = Completer<AuthTokens>();
      final h = Harness(refresh: (_) => refreshDone.future);

      final calls = [
        for (var i = 0; i < 5; i++) h.getSecured('/api/v1/students/$i'),
      ];
      // Let every call reach the server and get its 401 while the refresh is
      // still running.
      await pumpEventQueue();
      refreshDone.complete(newTokens);
      final responses = await Future.wait(calls);

      expect(h.refreshCalls, ['refresh-old']);
      expect(responses.map((r) => r.statusCode), everyElement(200));
    });

    test('a 401 arriving after a refresh retries without a second refresh '
        '(the old refresh token is never sent twice)', () async {
      final slowRequest = Completer<void>();
      final h = Harness(
        server: (request) async {
          if (request.path.endsWith('/slow') &&
              authorizationOf(request) == 'Bearer access-old') {
            await slowRequest.future;
          }
          return acceptsOnlyNewToken(request);
        },
      );

      // The slow call leaves with the old token, then a fast call refreshes.
      final slow = h.getSecured('/api/v1/slow');
      await pumpEventQueue();
      await h.getSecured('/api/v1/fast');
      // Now the slow call's 401 arrives, after the refresh finished.
      slowRequest.complete();
      final response = await slow;

      expect(response.statusCode, 200);
      expect(h.refreshCalls, ['refresh-old']);
    });

    test(
      'a call made during a refresh waits and leaves with the new token',
      () async {
        final refreshDone = Completer<AuthTokens>();
        final h = Harness(refresh: (_) => refreshDone.future);

        final first = h.getSecured('/api/v1/first');
        await pumpEventQueue();
        final second = h.getSecured('/api/v1/second');
        await pumpEventQueue();
        refreshDone.complete(newTokens);
        await Future.wait([first, second]);

        expect(
          [
            for (final r in h.adapter.requests)
              if (r.path.endsWith('/second')) authorizationOf(r),
          ],
          ['Bearer access-new'],
        );
      },
    );

    test('new tokens are persisted before retry', () async {
      final h = Harness(
        server: (request) async {
          Harness.log.add('request ${authorizationOf(request)}');
          return acceptsOnlyNewToken(request);
        },
      );

      await h.getSecured();

      expect(Harness.log, [
        'request Bearer access-old',
        'refresh refresh-old',
        'store.write access-new',
        'request Bearer access-new',
      ]);
      expect(h.store.tokens, newTokens);
    });

    test('sign out during in-flight refresh leaves no tokens', () async {
      final refreshDone = Completer<AuthTokens>();
      final h = Harness(refresh: (_) => refreshDone.future);

      final call = h.getSecured();
      await pumpEventQueue();
      // The user signs out while the refresh is on the wire.
      await h.store.clear();
      refreshDone.complete(newTokens);

      await expectLater(call, failsWithStatus(401));
      expect(h.store.tokens, isNull);
      expect(h.adapter.requests, hasLength(1));
    });

    test('a refresh that finishes after another account signed in keeps the '
        'new account', () async {
      const otherAccount = AuthTokens(
        accessToken: 'access-other',
        refreshToken: 'refresh-other',
      );
      final refreshDone = Completer<AuthTokens>();
      final h = Harness(refresh: (_) => refreshDone.future);

      final call = h.getSecured();
      await pumpEventQueue();
      await h.store.clear();
      await h.store.write(otherAccount);
      refreshDone.complete(newTokens);

      await expectLater(call, failsWithStatus(401));
      expect(h.store.tokens, otherAccount);
      expect(h.adapter.requests, hasLength(1));
    });

    test('a 401 that arrives after another sign-in is not retried with the '
        'new session\'s tokens', () async {
      const otherAccount = AuthTokens(
        accessToken: 'access-other',
        refreshToken: 'refresh-other',
      );
      final slowRequest = Completer<void>();
      final h = Harness(
        server: (request) async {
          if (authorizationOf(request) == 'Bearer access-old') {
            await slowRequest.future;
            return FakeReply.error(401, 'UNAUTHENTICATED');
          }
          if (authorizationOf(request) == 'Bearer access-other') {
            return const FakeReply(200, {'path': 'ok'});
          }
          return FakeReply.error(401, 'UNAUTHENTICATED');
        },
      );

      final call = h.getSecured();
      await pumpEventQueue();
      // Signed out and signed in again (perhaps as another account) while
      // the call was on the wire.
      await h.store.clear();
      await h.store.write(otherAccount);
      slowRequest.complete();

      await expectLater(
        call,
        throwsA(
          isA<DioException>()
              .having((e) => e.response?.statusCode, 'status', 401)
              .having((e) => e.error, 'error', isA<SessionChangedException>()),
        ),
      );
      expect(
        [for (final r in h.adapter.requests) authorizationOf(r)],
        ['Bearer access-old'],
      );
      expect(h.refreshCalls, isEmpty);
      expect(h.store.tokens, otherAccount);
      expect(h.sessionExpiredCalls, 0);
    });

    test('a refresh refused after sign-out and a new sign-in leaves the new '
        'session alone', () async {
      const otherAccount = AuthTokens(
        accessToken: 'access-other',
        refreshToken: 'refresh-other',
      );
      final refreshDone = Completer<AuthTokens>();
      final h = Harness(refresh: (_) => refreshDone.future);

      final call = h.getSecured();
      await pumpEventQueue();
      // Signing out revokes the old refresh token on the server, so the
      // refresh still on the wire is refused.
      await h.store.clear();
      await h.store.write(otherAccount);
      refreshDone.completeError(refreshRejected(401, 'INVALID_REFRESH_TOKEN'));

      await expectLater(call, failsWithStatus(401));
      expect(h.store.tokens, otherAccount);
      expect(h.sessionExpiredCalls, 0);
    });

    test('refresh 401 calls onSessionExpired and clears tokens', () async {
      final h = Harness(
        refresh: (_) async => throw refreshRejected(401, 'REFRESH_REUSED'),
      );

      final calls = [h.getSecured('/api/v1/a'), h.getSecured('/api/v1/b')];

      for (final call in calls) {
        await expectLater(call, failsWithStatus(401));
      }
      expect(h.refreshCalls, ['refresh-old']);
      expect(h.sessionExpiredCalls, 1);
      expect(h.store.tokens, isNull);
      expect(
        Harness.log,
        containsAllInOrder(['store.clear', 'sessionExpired']),
      );
    });

    test('a refresh that fails on the network keeps the session and reports '
        'the network error', () async {
      final h = Harness(
        refresh: (_) async => throw DioException.connectionError(
          requestOptions: RequestOptions(path: '/api/v1/auth/refresh'),
          reason: 'offline',
        ),
      );

      await expectLater(
        h.getSecured(),
        throwsA(
          isA<DioException>()
              .having((e) => e.type, 'type', DioExceptionType.connectionError)
              .having((e) => e.requestOptions.path, 'path', '/api/v1/me'),
        ),
      );
      expect(h.sessionExpiredCalls, 0);
      expect(h.store.tokens, oldTokens);
    });

    test('a refresh refused with 503 keeps the session', () async {
      final h = Harness(
        refresh: (_) async => throw refreshRejected(503, 'TRY_AGAIN'),
      );

      await expectLater(h.getSecured(), failsWithStatus(503));
      expect(h.sessionExpiredCalls, 0);
      expect(h.store.tokens, oldTokens);
    });

    test('a 401 that is not about the access token is not refreshed', () async {
      final h = Harness(
        server: (_) async => FakeReply.error(401, 'INVALID_CREDENTIALS'),
      );

      await expectLater(
        h.getSecured('/api/v1/me/password'),
        failsWithStatus(401),
      );
      expect(h.refreshCalls, isEmpty);
      expect(h.adapter.requests, hasLength(1));
    });

    test(
      'a retried call that is refused again is not refreshed again',
      () async {
        final h = Harness(
          server: (_) async => FakeReply.error(401, 'UNAUTHENTICATED'),
        );

        await expectLater(h.getSecured(), failsWithStatus(401));
        expect(h.refreshCalls, ['refresh-old']);
        expect(h.adapter.requests, hasLength(2));
      },
    );

    test('a keystore failure while saving the new pair fails the call '
        'instead of leaving it hanging', () async {
      final h = Harness();
      h.store.writeError = StateError('keystore');

      await expectLater(
        h.getSecured(),
        throwsA(
          isA<DioException>().having((e) => e.error, 'error', isStateError),
        ),
      );
    });

    test('other errors pass through untouched', () async {
      final h = Harness(
        server: (_) async => FakeReply.error(403, 'NOT_ALLOWED'),
      );

      await expectLater(h.getSecured(), failsWithStatus(403));
      expect(h.refreshCalls, isEmpty);
    });
  });
}
