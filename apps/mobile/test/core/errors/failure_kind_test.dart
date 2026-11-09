import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/errors/failure_kind.dart';
import 'package:sunbula/core/network/api_failure.dart';

void main() {
  test('no response is a connection failure', () {
    expect(failureKindOf(const NetworkFailure()), FailureKind.connection);
  });

  test('a refusal about what was sent is an input failure', () {
    for (final code in [
      'INVALID_CREDENTIALS',
      'INVALID_INVITE',
      'INVALID_PHONE',
      'PASSWORD_TOO_SHORT',
      'EDIT_WINDOW_CLOSED',
    ]) {
      expect(
        failureKindOf(ServerFailure(400, code, '')),
        FailureKind.input,
        reason: code,
      );
    }
  });

  test('an ended session is sessionExpired, even as a 401', () {
    for (final code in [
      'UNAUTHENTICATED',
      'INVALID_REFRESH_TOKEN',
      'REFRESH_REUSED',
    ]) {
      expect(
        failureKindOf(ServerFailure(401, code, '')),
        FailureKind.sessionExpired,
        reason: code,
      );
    }
    expect(
      failureKindOf(const ServerFailure(401, 'INVALID_CREDENTIALS', '')),
      FailureKind.input,
    );
  });

  test('a server in trouble, or an answer the app cannot read, is server', () {
    expect(
      failureKindOf(const ServerFailure(500, 'INTERNAL_ERROR', '')),
      FailureKind.server,
    );
    expect(
      failureKindOf(const ServerFailure(502, ServerFailure.unknownCode, '')),
      FailureKind.server,
    );
    expect(
      failureKindOf(const ServerFailure(429, 'TOO_MANY_REQUESTS', '')),
      FailureKind.server,
    );
    expect(
      failureKindOf(const ServerFailure(503, 'TRY_AGAIN', '')),
      FailureKind.server,
    );
    expect(
      failureKindOf(const ServerFailure(404, ServerFailure.unknownCode, '')),
      FailureKind.server,
    );
    expect(failureKindOf(const UnexpectedFailure(null)), FailureKind.server);
    expect(
      failureKindOf(const ServerFailure(400, 'UNREADABLE_PAYLOAD', '')),
      FailureKind.server,
    );
  });
}
