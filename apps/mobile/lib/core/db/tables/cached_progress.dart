import 'package:drift/drift.dart';

import 'utc_instant.dart';

/// A student's memorization progress, as `GET /students/{id}/progress`
/// answered.
@DataClassName('CachedProgressRow')
class CachedProgress extends Table {
  TextColumn get accountId => text()();
  TextColumn get studentId => text()();

  /// The progress (`StudentProgressDto`) as JSON.
  TextColumn get progressJson => text()();

  IntColumn get fetchedAt => integer().map(const UtcInstant())();

  @override
  Set<Column<Object>> get primaryKey => {accountId, studentId};
}
