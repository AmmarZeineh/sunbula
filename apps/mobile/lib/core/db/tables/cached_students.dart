import 'package:drift/drift.dart';

import 'utc_instant.dart';

/// The students of a circle the account teaches, as `GET
/// /circles/{id}/students` answered: one row per circle, so a circle
/// fetched with no students reads as empty, not as never fetched.
@DataClassName('CachedStudentsRow')
class CachedStudents extends Table {
  TextColumn get accountId => text()();
  TextColumn get circleId => text()();

  /// A JSON array of students (`StudentDto`), in the server's order.
  TextColumn get studentsJson => text()();

  IntColumn get fetchedAt => integer().map(const UtcInstant())();

  @override
  Set<Column<Object>> get primaryKey => {accountId, circleId};
}
