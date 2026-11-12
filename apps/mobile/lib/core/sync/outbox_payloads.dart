import '../domain/local_date.dart';
import 'outbox_item.dart';

/// The most records one attendance request may carry (the API's limit).
const int attendanceMaxRecords = 200;

/// The attendance statuses the API knows.
const Set<String> attendanceStatuses = {'PRESENT', 'ABSENT', 'LATE', 'EXCUSED'};

/// [payload] checked for [kind], with every `recordedAt` as a UTC instant
/// (ISO-8601 with `Z`). Throws [ArgumentError] when it is not a payload of
/// that kind (see [OutboxKind]).
Map<String, Object?> normalizedPayload(
  OutboxKind kind,
  Map<String, Object?> payload,
) {
  try {
    return switch (kind) {
      OutboxKind.attendance => AttendancePayload.fromJson(payload).toJson(),
      OutboxKind.recitation => _normalizedRecitation(payload),
    };
  } on FormatException catch (e) {
    throw ArgumentError.value(payload, 'payload', e.message);
  }
}

/// One student's attendance record in a queued item.
final class QueuedAttendanceRecord {
  const QueuedAttendanceRecord({
    required this.clientRecordId,
    required this.studentId,
    required this.status,
    required this.recordedAt,
  });

  /// Throws [FormatException] when [json] is not a record.
  factory QueuedAttendanceRecord.fromJson(Object? json) {
    if (json is! Map) {
      throw const FormatException('An attendance record is an object');
    }
    final status = _text(json, 'status');
    if (!attendanceStatuses.contains(status)) {
      throw FormatException('Unknown attendance status', status);
    }
    return QueuedAttendanceRecord(
      clientRecordId: _text(json, 'clientRecordId'),
      studentId: _text(json, 'studentId'),
      status: status,
      recordedAt: _instant(json, 'recordedAt'),
    );
  }

  /// Made on the phone for this record, and kept across retries.
  final String clientRecordId;
  final String studentId;
  final String status;

  /// When it was recorded, in UTC.
  final DateTime recordedAt;

  Map<String, Object?> toJson() => {
    'clientRecordId': clientRecordId,
    'studentId': studentId,
    'status': status,
    'recordedAt': recordedAt.toIso8601String(),
  };
}

/// The payload of an attendance item: one circle's records for one date,
/// at most one per student.
final class AttendancePayload {
  AttendancePayload({
    required this.circleId,
    required this.date,
    required List<QueuedAttendanceRecord> records,
  }) : records = List.unmodifiable(records);

  /// Throws [FormatException] when [json] is not an attendance payload.
  factory AttendancePayload.fromJson(Map<Object?, Object?> json) {
    final records = json['records'];
    if (records is! List || records.isEmpty) {
      throw const FormatException('Attendance needs at least one record');
    }
    if (records.length > attendanceMaxRecords) {
      throw const FormatException('Too many attendance records');
    }
    final payload = AttendancePayload(
      circleId: _text(json, 'circleId'),
      date: LocalDate.parse(_text(json, 'date')),
      records: [for (final r in records) QueuedAttendanceRecord.fromJson(r)],
    );
    if (payload.studentIds.length != records.length) {
      throw const FormatException('A student appears more than once');
    }
    if ({for (final r in payload.records) r.clientRecordId}.length !=
        records.length) {
      throw const FormatException('A client record id appears more than once');
    }
    return payload;
  }

  final String circleId;
  final LocalDate date;
  final List<QueuedAttendanceRecord> records;

  Set<String> get studentIds => {for (final r in records) r.studentId};

  /// Whether [other] is for the same circle and date.
  bool sameSheetAs(AttendancePayload other) =>
      circleId == other.circleId && date == other.date;

  /// This payload without the records of [students].
  AttendancePayload without(Set<String> students) => AttendancePayload(
    circleId: circleId,
    date: date,
    records: [
      for (final r in records)
        if (!students.contains(r.studentId)) r,
    ],
  );

  /// This payload with [newer]'s records replacing those of the same
  /// students, the new ones last.
  AttendancePayload followedBy(AttendancePayload newer) => AttendancePayload(
    circleId: circleId,
    date: date,
    records: [...without(newer.studentIds).records, ...newer.records],
  );

  /// Only the records whose client ids are in [clientRecordIds].
  AttendancePayload only(Set<String> clientRecordIds) => AttendancePayload(
    circleId: circleId,
    date: date,
    records: [
      for (final r in records)
        if (clientRecordIds.contains(r.clientRecordId)) r,
    ],
  );

  Map<String, Object?> toJson() => {
    'circleId': circleId,
    'date': date.toString(),
    'records': [for (final r in records) r.toJson()],
  };
}

/// A recitation payload: the submit body with the student it is for. Only
/// what the queue relies on is checked here; the server judges the rest.
Map<String, Object?> _normalizedRecitation(Map<String, Object?> payload) {
  _text(payload, 'studentId');
  _text(payload, 'idempotencyKey');
  final sessionDate = payload['sessionDate'];
  if (sessionDate != null) {
    LocalDate.parse(_text(payload, 'sessionDate'));
  }
  return {
    ...payload,
    'recordedAt': _instant(payload, 'recordedAt').toIso8601String(),
  };
}

String _text(Map<Object?, Object?> json, String key) {
  final value = json[key];
  if (value is! String || value.isEmpty) {
    throw FormatException('`$key` must be a non-empty string', value);
  }
  return value;
}

/// An instant: a [DateTime], or an ISO-8601 date and time that names its
/// offset (a time without one would be read in the phone's zone, and a date
/// alone is no instant). In UTC.
DateTime _instant(Map<Object?, Object?> json, String key) {
  final value = json[key];
  if (value is DateTime) {
    return value.toUtc();
  }
  if (value is String && _zoned.hasMatch(value)) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) {
      return parsed.toUtc();
    }
  }
  throw FormatException('`$key` must be an instant with its offset', value);
}

/// A time (after `T` or a space) that ends with its offset.
final RegExp _zoned = RegExp(r'[T ]\d{2}.*([zZ]|[+-]\d{2}(:?\d{2})?)$');
