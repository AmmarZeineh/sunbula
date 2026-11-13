import 'package:drift/drift.dart';

import 'utc_instant.dart';

/// A class the teacher ended on this phone: one row per account, circle and
/// Damascus date. Local only; the server has no such notion, so nothing of
/// it is ever sent.
@DataClassName('EndedSessionRow')
class EndedSessions extends Table {
  TextColumn get accountId => text()();
  TextColumn get circleId => text()();

  /// The class date, `YYYY-MM-DD` in Asia/Damascus.
  TextColumn get date => text()();

  IntColumn get endedAt => integer().map(const UtcInstant())();

  @override
  Set<Column<Object>> get primaryKey => {accountId, circleId, date};
}
