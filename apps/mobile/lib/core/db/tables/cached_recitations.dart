import 'package:drift/drift.dart';

import 'utc_instant.dart';

/// A student's latest recitations, newest first, each with its mistakes, as
/// `GET /students/{id}/recitations` answered.
@DataClassName('CachedRecitationsRow')
class CachedRecitations extends Table {
  TextColumn get accountId => text()();
  TextColumn get studentId => text()();

  /// A JSON array of recitations (`RecitationDto`).
  TextColumn get recitationsJson => text()();

  IntColumn get fetchedAt => integer().map(const UtcInstant())();

  @override
  Set<Column<Object>> get primaryKey => {accountId, studentId};
}
