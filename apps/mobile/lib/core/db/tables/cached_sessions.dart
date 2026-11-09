import 'package:drift/drift.dart';

import 'utc_instant.dart';

/// A circle's attendance sheet for one Damascus date, as `GET
/// /circles/{id}/sessions/today` (or the attendance sync) answered.
@DataClassName('CachedSessionRow')
class CachedSessions extends Table {
  TextColumn get accountId => text()();
  TextColumn get circleId => text()();

  /// The session date, `YYYY-MM-DD` in Asia/Damascus.
  TextColumn get date => text()();

  /// The sheet (`TodaySessionResponseDto`) as JSON.
  TextColumn get sheetJson => text()();

  IntColumn get fetchedAt => integer().map(const UtcInstant())();

  @override
  Set<Column<Object>> get primaryKey => {accountId, circleId, date};
}
