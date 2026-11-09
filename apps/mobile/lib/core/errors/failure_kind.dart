import '../network/api_failure.dart';

/// What a failure means to the person, which decides how it is shown:
/// - an action's failure drops a `SunbulaSnackbar` (an [input] one also marks
///   the field at fault);
/// - a screen whose data failed to load shows a `FailureView`.
enum FailureKind {
  /// The server refused what was sent, such as a wrong password or code.
  input,

  /// No answer: offline, a timeout, a dropped connection.
  connection,

  /// The server is in trouble or busy, or its answer could not be read.
  server,

  /// The session ended; the person must sign in again.
  sessionExpired,
}

/// The [FailureKind] of an API call's [failure].
FailureKind failureKindOf(ApiFailure failure) => switch (failure) {
  NetworkFailure() => FailureKind.connection,
  ServerFailure(:final status) when status >= 500 => FailureKind.server,
  ServerFailure(:final code) => failureKindOfCode(code),
  UnexpectedFailure() => FailureKind.server,
};

/// The [FailureKind] of an API error [code] (when only the code is known).
FailureKind failureKindOfCode(String code) {
  if (_sessionCodes.contains(code)) {
    return FailureKind.sessionExpired;
  }
  if (_serverCodes.contains(code)) {
    return FailureKind.server;
  }
  return FailureKind.input;
}

const Set<String> _sessionCodes = {
  'UNAUTHENTICATED',
  'INVALID_REFRESH_TOKEN',
  'REFRESH_REUSED',
};

/// Codes that say nothing about what the person typed: the server is busy or
/// failed, or the app sent something it should never send.
const Set<String> _serverCodes = {
  ServerFailure.unknownCode,
  'INTERNAL_ERROR',
  'TRY_AGAIN',
  'TOO_MANY_REQUESTS',
  'REQUEST_FAILED',
  'ROUTE_NOT_FOUND',
  'METHOD_NOT_ALLOWED',
  'UNSUPPORTED_MEDIA_TYPE',
  'PAYLOAD_TOO_LARGE',
  'MALFORMED_REQUEST',
  'UNREADABLE_PAYLOAD',
  'IDEMPOTENCY_KEY_REUSED',
};
