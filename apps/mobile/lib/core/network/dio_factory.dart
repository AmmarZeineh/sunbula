import 'package:dio/dio.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../storage/token_store.dart';
import 'auth_interceptor.dart';

/// Builds the generated API client on one dio that carries the
/// [AuthInterceptor].
///
/// Refreshing goes through a second, bare dio: it never waits on the
/// interceptor it serves, and never sends a bearer token.
/// [onAuthenticatedResponse] runs after each successful call made with the
/// access token (see `SessionAlive`). [httpClientAdapter] replaces the
/// network in tests.
SunbulaApi createSunbulaApi({
  required String baseUrl,
  required TokenStore tokenStore,
  required void Function() onSessionExpired,
  void Function()? onAuthenticatedResponse,
  HttpClientAdapter? httpClientAdapter,
}) {
  Dio newDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    if (httpClientAdapter != null) {
      dio.httpClientAdapter = httpClientAdapter;
    }
    return dio;
  }

  final authApi = SunbulaApi(
    dio: newDio(),
    interceptors: const [],
  ).getAuthApi();
  final dio = newDio();
  dio.interceptors.add(
    AuthInterceptor(
      dio: dio,
      tokenStore: tokenStore,
      refresh: (refreshToken) async {
        final response = await authApi.authControllerRefreshRoute(
          refreshDto: RefreshDto((b) => b.refreshToken = refreshToken),
        );
        final pair = response.data!;
        return AuthTokens(
          accessToken: pair.accessToken,
          refreshToken: pair.refreshToken,
        );
      },
      onSessionExpired: onSessionExpired,
    ),
  );
  if (onAuthenticatedResponse != null) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onResponse: (response, handler) {
          if (response.requestOptions.headers['Authorization'] != null) {
            onAuthenticatedResponse();
          }
          handler.next(response);
        },
      ),
    );
  }
  // An empty list keeps the generated client from adding its own auth
  // interceptors; ours is already on the dio.
  return SunbulaApi(dio: dio, interceptors: const []);
}
