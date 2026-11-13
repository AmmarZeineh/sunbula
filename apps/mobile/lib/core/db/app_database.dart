import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../sync/outbox_item.dart';
import 'app_database.steps.dart';
import 'database_directory.dart';
import 'tables/cached_progress.dart';
import 'tables/cached_recitations.dart';
import 'tables/cached_sessions.dart';
import 'tables/cached_students.dart';
import 'tables/ended_sessions.dart';
import 'tables/outbox_items.dart';
import 'tables/utc_instant.dart';

part 'app_database.g.dart';

/// The phone's own database: the outbound queue, the offline cache and the
/// classes ended on this phone.
///
/// Every row belongs to one account (`accountId`), so a second account
/// signing in on the phone neither sees nor sends the first one's data.
///
/// Raising [schemaVersion] needs a migration step and a schema export: run
/// `dart run drift_dev make-migrations` (see `build.yaml`), which snapshots
/// the schema under `drift_schemas/` and extends `test/drift/`.
@DriftDatabase(
  tables: [
    OutboxItems,
    CachedStudents,
    CachedProgress,
    CachedRecitations,
    CachedSessions,
    EndedSessions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The database file on the phone, `sunbula.sqlite` in
  /// [databaseDirectory]: out of the user's files and out of backups.
  factory AppDatabase.onDevice() => AppDatabase(
    driftDatabase(
      name: 'sunbula',
      native: const DriftNativeOptions(databaseDirectory: databaseDirectory),
    ),
  );

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // Version 2 (2026-11-13): the classes ended on this phone.
      from1To2: (m, schema) => m.createTable(schema.endedSessions),
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
