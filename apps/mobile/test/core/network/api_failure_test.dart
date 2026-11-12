import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/network/api_failure.dart';

final RequestOptions request = RequestOptions(path: '/api/v1/me');

DioException badResponse(int status, Object? data) => DioException(
  requestOptions: request,
  type: DioExceptionType.badResponse,
  response: Response<Object?>(
    requestOptions: request,
    statusCode: status,
    data: data,
  ),
);

DioException ofType(DioExceptionType type, {Object? error}) =>
    DioException(requestOptions: request, type: type, error: error);

void main() {
  group('fromDioException', () {
    test('maps {error:{code,message}} to ServerFailure', () {
      final failure = ApiFailure.fromDioException(
        badResponse(400, {
          'error': {
            'code': 'RECORDED_AT_IN_FUTURE',
            'message': 'recordedAt is in the future',
          },
        }),
      );

      expect(
        failure,
        isA<ServerFailure>()
            .having((f) => f.status, 'status', 400)
            .having((f) => f.code, 'code', 'RECORDED_AT_IN_FUTURE')
            .having((f) => f.message, 'message', 'recordedAt is in the future'),
      );
    });

    test('reads the error body when it arrives as a JSON string', () {
      final failure = ApiFailure.fromDioException(
        badResponse(409, '{"error":{"code":"MOSQUE_ACTIVE","message":"m"}}'),
      );

      expect(
        failure,
        isA<ServerFailure>().having((f) => f.code, 'code', 'MOSQUE_ACTIVE'),
      );
    });

    test('a response without the error body keeps its status as UNKNOWN', () {
      for (final data in <Object?>[
        null,
        '<html>Bad Gateway</html>',
        {'message': 'no envelope'},
        {
          'error': {'code': 42},
        },
      ]) {
        expect(
          ApiFailure.fromDioException(badResponse(502, data)),
          isA<ServerFailure>()
              .having((f) => f.status, 'status', 502)
              .having((f) => f.code, 'code', ServerFailure.unknownCode),
          reason: '$data',
        );
      }
    });

    test('a 2xx response the client could not parse is UnexpectedFailure', () {
      // What the generated client throws when deserializing a success fails.
      final cause = StateError('Deserializing failed');
      for (final status in [200, 201, 204]) {
        final failure = ApiFailure.fromDioException(
          DioException(
            requestOptions: request,
            type: DioExceptionType.unknown,
            error: cause,
            response: Response<Object?>(
              requestOptions: request,
              statusCode: status,
              data: '{"id":',
            ),
          ),
        );

        expect(
          failure,
          isA<UnexpectedFailure>().having((f) => f.cause, 'cause', cause),
          reason: '$status',
        );
      }
    });

    test('timeouts and connection errors are NetworkFailure', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.connectionError,
      ]) {
        expect(
          ApiFailure.fromDioException(ofType(type)),
          isA<NetworkFailure>(),
          reason: '$type',
        );
      }
    });

    test('a socket error of an unknown type is NetworkFailure', () {
      expect(
        ApiFailure.fromDioException(
          ofType(
            DioExceptionType.unknown,
            error: const SocketException('down'),
          ),
        ),
        isA<NetworkFailure>(),
      );
    });

    test('anything else is UnexpectedFailure with its cause', () {
      final cause = StateError('bad json');
      final failure = ApiFailure.fromDioException(
        ofType(DioExceptionType.unknown, error: cause),
      );

      expect(
        failure,
        isA<UnexpectedFailure>().having((f) => f.cause, 'cause', cause),
      );
      expect(
        ApiFailure.fromDioException(ofType(DioExceptionType.cancel)),
        isA<UnexpectedFailure>(),
      );
      expect(
        ApiFailure.fromDioException(ofType(DioExceptionType.badCertificate)),
        isA<UnexpectedFailure>(),
      );
    });
  });

  group('isPermanent', () {
    ServerFailure server(int status) => ServerFailure(status, 'X', 'x');

    test('4xx responses are permanent', () {
      for (final status in [400, 401, 403, 404, 409, 413, 422]) {
        expect(server(status).isPermanent, isTrue, reason: '$status');
      }
    });

    test('408/429/5xx/network are not permanent', () {
      for (final status in [408, 429, 500, 502, 503, 504]) {
        expect(server(status).isPermanent, isFalse, reason: '$status');
      }
      expect(const NetworkFailure().isPermanent, isFalse);
    });

    test('an unexpected failure is not permanent', () {
      expect(const UnexpectedFailure(null).isPermanent, isFalse);
    });
  });
}
