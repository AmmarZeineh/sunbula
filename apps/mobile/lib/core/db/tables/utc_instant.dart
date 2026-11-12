import 'package:drift/drift.dart';

/// Stores an instant as UTC microseconds since the epoch.
///
/// Microseconds keep two writes in the same second apart, and an integer
/// orders the same way as the instants it holds (an ISO string does not:
/// Dart drops trailing zero microseconds). Reads come back in UTC.
class UtcInstant extends TypeConverter<DateTime, int> {
  const UtcInstant();

  @override
  DateTime fromSql(int fromDb) =>
      DateTime.fromMicrosecondsSinceEpoch(fromDb, isUtc: true);

  @override
  int toSql(DateTime value) => value.toUtc().microsecondsSinceEpoch;
}
