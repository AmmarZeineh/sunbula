import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

/// Why an API call failed, in the terms the app acts on.
sealed class ApiFailure implements Exception {
  const ApiFailure();

  /// Maps a dio error. An error response is a [ServerFailure] (its code read
  /// from the API's `{error: {code, message}}` body); no response because of
  /// the network is a [NetworkFailure]; anything else, such as a 2xx response
  /// the client could not parse, is an [UnexpectedFailure].
  factory ApiFailure.fromDioException(DioException e) {
    final status = e.response?.statusCode;
    if (status != null && (status < 200 || status >= 300)) {
      final (code, message) = _errorBody(e.response!.data);
      return ServerFailure(status, code, message);
    }
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => const NetworkFailure(),
      DioExceptionType.unknown when e.error is SocketException =>
        const NetworkFailure(),
      _ => UnexpectedFailure(e.error ?? e),
    };
  }

  /// True when sending the same request again cannot succeed: a 4xx other
  /// than 408 (timeout) and 429 (rate limited). Queued writes that fail
  /// permanently are kept aside instead of retried.
  bool get isPermanent;
}

/// No response: offline, a timeout, or the connection dropped.
final class NetworkFailure extends ApiFailure {
  const NetworkFailure();

  @override
  bool get isPermanent => false;

  @override
  String toString() => 'NetworkFailure()';
}

/// The API answered with an error status.
final class ServerFailure extends ApiFailure {
  const ServerFailure(this.status, this.code, this.message);

  /// The [code] of a response without the API's error body.
  static const String unknownCode = 'UNKNOWN';

  final int status;

  /// The API's stable SCREAMING_SNAKE code, or [unknownCode].
  final String code;

  /// The API's English message, for logs only; users see `error_<code>`.
  final String message;

  @override
  bool get isPermanent =>
      status >= 400 && status < 500 && status != 408 && status != 429;

  @override
  String toString() => 'ServerFailure($status, $code, $message)';
}

/// Anything else, such as a response the client could not parse.
final class UnexpectedFailure extends ApiFailure {
  const UnexpectedFailure(this.cause);

  final Object? cause;

  @override
  bool get isPermanent => false;

  @override
  String toString() => 'UnexpectedFailure($cause)';
}

(String code, String message) _errorBody(Object? data) {
  Object? body = data;
  if (body is String) {
    try {
      body = jsonDecode(body);
    } on FormatException {
      body = null;
    }
  }
  if (body is Map && body['error'] is Map) {
    final error = body['error'] as Map;
    final code = error['code'];
    final message = error['message'];
    if (code is String && code.isNotEmpty) {
      return (code, message is String ? message : '');
    }
  }
  return (ServerFailure.unknownCode, '');
}
