import 'package:freezed_annotation/freezed_annotation.dart';

part 'outbox_item.freezed.dart';

/// What a queued write is, and so how its payload reads.
enum OutboxKind {
  /// One circle's attendance for one date: the body of `PUT
  /// /circles/{id}/sessions/{date}/attendance` with its path,
  /// `{circleId, date, records: [{clientRecordId, studentId, status,
  /// recordedAt}]}`. A student appears once.
  attendance,

  /// One recitation: the body of `POST /students/{id}/recitations` with its
  /// path, `{studentId, idempotencyKey, recordedAt, sessionDate, from, to,
  /// grade, note?, mistakes}`.
  recitation,
}

/// Where a queued write stands.
enum OutboxState {
  /// Waiting to be sent (perhaps not before `nextAttemptAt`).
  pending,

  /// On the wire. Left so by a crash, it goes back to [pending] at the next
  /// start; the server answers a repeat as the same write.
  sending,

  /// The server refused it for good (`lastErrorCode` says why). It is kept,
  /// counted as unsent, and sent again only on a retry.
  failed,
}

/// One write recorded on the phone and not yet accepted by the server.
@freezed
abstract class OutboxItem with _$OutboxItem {
  const factory OutboxItem({
    required String id,
    required String accountId,
    required OutboxKind kind,
    required Map<String, Object?> payload,

    /// When it was queued (UTC): the order items are sent in.
    required DateTime createdAt,
    required int attempts,

    /// Not to be sent before then (UTC); null when it may go now.
    DateTime? nextAttemptAt,
    String? lastErrorCode,
    required OutboxState state,
  }) = _OutboxItem;

  const OutboxItem._();

  /// How many records it carries: one per student for attendance, one for
  /// a recitation.
  int get recordCount => switch (kind) {
    OutboxKind.attendance => (payload['records'] as List?)?.length ?? 0,
    OutboxKind.recitation => 1,
  };
}
