import 'package:dio/dio.dart';

import '../storage/token_store.dart';
import 'api_failure.dart';

/// Trades a refresh token for a new pair (`POST /auth/refresh`). Throws the
/// [DioException] of a failed call.
typedef TokenRefresher = Future<AuthTokens> Function(String refreshToken);

/// The error of a call that failed with its own 401 instead of being
/// retried: the session it was made in had been replaced (signed out, then
/// signed in again, perhaps as another account) by the time the 401 came
/// back, and the new session's tokens are not the call's to use.
final class SessionChangedException implements Exception {
  const SessionChangedException();

  @override
  String toString() => 'SessionChangedException()';
}

/// Puts the access token on every route that needs one and renews an expired
/// session once, transparently.
///
/// The API rotates refresh tokens with strict reuse detection: a refresh token
/// sent twice revokes the whole session. So, within this isolate:
/// - one refresh runs at a time, and every 401 that arrives meanwhile awaits
///   that same refresh;
/// - a 401 for a token that has already been replaced is retried with the
///   current token instead of refreshing again, but only when this
///   interceptor replaced it (the same session): a 401 for a session that a
///   sign-out and a new sign-in replaced fails with its own 401, with a
///   [SessionChangedException] as its error;
/// - the new pair is written to the [TokenStore] before any retry, so a crash
///   after the refresh cannot leave the used refresh token behind;
/// - the new pair is written only over the pair it was refreshed from, so a
///   sign-out during the refresh stays signed out.
/// A refresh refused with 401 clears the tokens it was made from, if they are
/// still stored, and then calls [onSessionExpired].
///
/// Any other error thrown here (such as the keystore refusing a write) fails
/// the call: dio observes the futures these callbacks return.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._dio,
    required this._tokenStore,
    required this._refresh,
    required this._onSessionExpired,
  });

  /// The dio this interceptor is added to; retries go through it again.
  final Dio _dio;
  final TokenStore _tokenStore;
  final TokenRefresher _refresh;
  final void Function() _onSessionExpired;

  /// The refresh in progress, shared by every 401 that arrives meanwhile.
  Future<AuthTokens?>? _refreshing;

  /// The latest access tokens this interceptor replaced, each with the one
  /// it was replaced by: the session's line, oldest first.
  final Map<String, String> _replacedBy = {};

  /// How many replacements [_replacedBy] keeps: more than a call stays on
  /// the wire for.
  static const int _replacementsKept = 16;

  static const String _retriedKey = 'sunbula.auth.retried';
  static const String _expiredAccessCode = 'UNAUTHENTICATED';

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_needsBearer(options)) {
      return handler.next(options);
    }
    // A request leaving during a refresh would only earn a 401: wait.
    final refreshing = _refreshing;
    if (refreshing != null) {
      await refreshing.then<void>((_) {}, onError: (Object _) {});
    }
    final tokens = await _tokenStore.read();
    if (tokens != null) {
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final sentToken = _sentAccessToken(options);
    if (sentToken == null ||
        options.extra[_retriedKey] == true ||
        !_isExpiredAccess(err)) {
      return handler.next(err);
    }
    try {
      final tokens = await _currentTokens(sentToken);
      if (tokens == null) {
        // Signed out meanwhile (or the session ended during the refresh):
        // the call fails with its own 401.
        return handler.next(err);
      }
      if (!_sameSession(sentToken, tokens.accessToken)) {
        // Signed out and signed in again meanwhile: the new session's tokens
        // are not this call's to use.
        return handler.next(_sessionChanged(err));
      }
      options.extra[_retriedKey] = true;
      handler.resolve(await _dio.fetch<Object?>(options));
    } on DioException catch (failure) {
      handler.next(
        identical(failure.requestOptions, options)
            ? failure
            : _asFailureOf(options, failure),
      );
    }
  }

  /// Tokens newer than the request's [sentToken]: the stored pair when another
  /// call has refreshed already (or another session is stored), else the
  /// result of the one shared refresh. Null when signed out or when the
  /// refresh ended the session.
  Future<AuthTokens?> _currentTokens(String sentToken) =>
      _refreshing ??= _refreshIfStill(sentToken).whenComplete(() {
        _refreshing = null;
      });

  Future<AuthTokens?> _refreshIfStill(String sentToken) async {
    final stored = await _tokenStore.read();
    if (stored == null || stored.accessToken != sentToken) {
      return stored;
    }
    final AuthTokens fresh;
    try {
      fresh = await _refresh(stored.refreshToken);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // Only the session refreshed from ends; one signed out (or replaced
        // by a new sign-in) meanwhile is no longer this refresh's to end.
        if (await _tokenStore.replace(stored, null)) {
          _onSessionExpired();
        }
        return null;
      }
      rethrow;
    }
    // Signed out (or signed in again) while the refresh was on the wire:
    // the new pair belongs to a session that has ended, so drop it.
    if (!await _tokenStore.replace(stored, fresh)) {
      return null;
    }
    _replacedBy[stored.accessToken] = fresh.accessToken;
    if (_replacedBy.length > _replacementsKept) {
      _replacedBy.remove(_replacedBy.keys.first);
    }
    return fresh;
  }

  /// Whether [current] is [sent] or replaced it through this interceptor's
  /// refreshes: the session the call was made in.
  bool _sameSession(String sent, String current) {
    var token = sent;
    for (var i = 0; i <= _replacementsKept; i++) {
      if (token == current) {
        return true;
      }
      final next = _replacedBy[token];
      if (next == null) {
        return false;
      }
      token = next;
    }
    return false;
  }

  /// [err], the call's own 401, marked as failed by a change of session.
  static DioException _sessionChanged(DioException err) => DioException(
    requestOptions: err.requestOptions,
    response: err.response,
    type: err.type,
    error: const SessionChangedException(),
    stackTrace: err.stackTrace,
    message: 'The session the call was made in was replaced',
  );

  /// The generated client marks routes that need a token in `extra`.
  static bool _needsBearer(RequestOptions options) {
    final secure = options.extra['secure'];
    return secure is List &&
        secure.any((scheme) => scheme is Map && scheme['scheme'] == 'bearer');
  }

  static String? _sentAccessToken(RequestOptions options) {
    final header = options.headers['Authorization'];
    return header is String && header.startsWith('Bearer ')
        ? header.substring('Bearer '.length)
        : null;
  }

  /// Only a missing, invalid or expired access token is worth a refresh; a
  /// 401 such as INVALID_CREDENTIALS (wrong current password) is the answer.
  static bool _isExpiredAccess(DioException err) {
    if (err.response?.statusCode != 401) {
      return false;
    }
    final failure = ApiFailure.fromDioException(err);
    return failure is ServerFailure && failure.code == _expiredAccessCode;
  }

  /// [failure] (of the refresh call) reported as the failure of [options].
  static DioException _asFailureOf(
    RequestOptions options,
    DioException failure,
  ) => DioException(
    requestOptions: options,
    response: failure.response,
    type: failure.type,
    error: failure.error,
    stackTrace: failure.stackTrace,
    message: failure.message,
  );
}
