import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// What the fake server answers: a status and a JSON body.
class FakeReply {
  const FakeReply(this.status, [this.body]);

  /// The API's error envelope, `{error: {code, message}}`.
  FakeReply.error(this.status, String code)
    : body = {
        'error': {'code': code, 'message': code},
      };

  final int status;
  final Object? body;
}

/// A dio adapter that answers every request through [handler] and records
/// the requests it saw, in order, as they were when sent (a retry reuses and
/// changes the same options).
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  final Future<FakeReply> Function(RequestOptions request) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final sent = options.copyWith(headers: Map.of(options.headers));
    requests.add(sent);
    final reply = await handler(sent);
    return ResponseBody.fromString(
      reply.body == null ? '' : jsonEncode(reply.body),
      reply.status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// The `extra` the generated client puts on a route that needs a bearer token.
const Map<String, Object?> bearerSecured = {
  'secure': [
    {'type': 'http', 'scheme': 'bearer', 'name': 'bearer'},
  ],
};

/// The `Authorization` header a request carried, or null.
String? authorizationOf(RequestOptions request) =>
    request.headers['Authorization'] as String?;
