import 'package:dio/dio.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../network/api_failure.dart';
import 'outbox_item.dart';
import 'outbox_payloads.dart';
import 'outbox_repository.dart';
import 'sync_errors.dart';

/// How one attempt to send an outbox item ended.
sealed class SendOutcome {
  const SendOutcome();
}

/// The server took the request. For attendance, [rejected] lists the
/// records it refused one by one (the others are applied).
///
/// [answer] is the server's answer as JSON, for the cache: the date's sheet
/// for attendance, the recitation for a recitation. It is null when the
/// answer could not be read (that error is reported): the write is applied
/// all the same, and sending it again would only repeat it.
final class Delivered extends SendOutcome {
  const Delivered({this.rejected = const [], this.answer});

  final List<RejectedRecord> rejected;
  final Map<String, Object?>? answer;
}

/// The request failed: refused by the server, or never answered.
final class SendFailed extends SendOutcome {
  const SendFailed(this.failure);

  final ApiFailure failure;
}

/// The payload cannot form a request at all (a bug, or a payload from
/// another version of the app). Sending it again cannot help.
final class Unsendable extends SendOutcome {
  const Unsendable();

  /// The error code it is kept under.
  static const String code = 'MALFORMED_REQUEST';
}

/// Sends one outbox item to the server.
abstract interface class OutboxSender {
  Future<SendOutcome> send(OutboxItem item);
}

/// [OutboxSender] over the generated API client, whose dio carries the
/// auth interceptor (an expired access token is refreshed on the way).
final class ApiOutboxSender implements OutboxSender {
  ApiOutboxSender(this._api)
    : _attendance = _api.getAttendanceApi(),
      _recitations = _api.getRecitationsApi();

  final SunbulaApi _api;
  final AttendanceApi _attendance;
  final RecitationsApi _recitations;

  @override
  Future<SendOutcome> send(OutboxItem item) async {
    final Future<SendOutcome> Function() request;
    try {
      request = switch (item.kind) {
        OutboxKind.attendance => _attendanceRequest(item.payload),
        OutboxKind.recitation => _recitationRequest(item.payload),
      };
    } on Object {
      return const Unsendable();
    }
    try {
      return await request();
    } on DioException catch (e) {
      if (e.response?.statusCode case final status?
          when status >= 200 && status < 300) {
        // Applied, but the answer could not be read (an attendance request's
        // refusals, if any, go with it).
        return _unreadAnswer(e.error ?? e, e.stackTrace);
      }
      return SendFailed(ApiFailure.fromDioException(e));
    }
  }

  static Delivered _unreadAnswer(Object error, StackTrace? stack) {
    reportSyncError(error, stack, 'while reading the answer to a queued write');
    return const Delivered();
  }

  /// `PUT /circles/{id}/sessions/{date}/attendance`. Throws when the
  /// payload cannot form the request.
  Future<SendOutcome> Function() _attendanceRequest(
    Map<String, Object?> payload,
  ) {
    final attendance = AttendancePayload.fromJson(payload);
    final body = _api.serializers.deserializeWith(
      SyncAttendanceDto.serializer,
      {
        'records': [for (final r in attendance.records) r.toJson()],
      },
    )!;
    return () async {
      final response = await _attendance.attendanceControllerSync(
        id: attendance.circleId,
        date: attendance.date.toString(),
        syncAttendanceDto: body,
      );
      final answer = response.data;
      if (answer == null) {
        return _unreadAnswer(
          StateError('An empty answer to a queued attendance request'),
          StackTrace.current,
        );
      }
      return Delivered(
        rejected: [
          for (final result in answer.results)
            if (result.outcome ==
                SyncAttendanceResponseDtoResultsInnerOutcomeEnum.rejected)
              (
                clientRecordId: result.clientRecordId,
                code: result.code ?? ServerFailure.unknownCode,
              ),
        ],
        answer: _json(
          _api.serializers.serializeWith(
            SyncAttendanceResponseDto.serializer,
            answer,
          ),
        ),
      );
    };
  }

  /// `POST /students/{id}/recitations`. Throws when the payload cannot form
  /// the request.
  Future<SendOutcome> Function() _recitationRequest(
    Map<String, Object?> payload,
  ) {
    final studentId = payload['studentId']! as String;
    final body = _api.serializers.deserializeWith(
      SubmitRecitationDto.serializer,
      {...payload}..remove('studentId'),
    )!;
    return () async {
      final response = await _recitations.recitationsControllerSubmit(
        id: studentId,
        submitRecitationDto: body,
      );
      final answer = response.data;
      if (answer == null) {
        return _unreadAnswer(
          StateError('An empty answer to a queued recitation'),
          StackTrace.current,
        );
      }
      return Delivered(
        answer: _json(
          _api.serializers.serializeWith(RecitationDto.serializer, answer),
        ),
      );
    };
  }

  static Map<String, Object?> _json(Object? json) =>
      (json! as Map).cast<String, Object?>();
}
