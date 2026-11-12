import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/db/app_database.dart';

import 'generated/schema.dart';

/// The schema of every released version lives in `drift_schemas/app/`, and
/// `generated/` holds a database class for each.
///
/// To change the schema: raise `AppDatabase.schemaVersion`, write the
/// migration step, then run `dart run drift_dev make-migrations`. It adds
/// the new version's snapshot and test database, and the loop below then
/// checks the step from every earlier version. Migrations that rewrite
/// existing rows also deserve a data test (see
/// https://drift.simonbinder.eu/migrations/tests/#verifying-data-integrity).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('a new database has the schema of the latest snapshot', () async {
    final latest = GeneratedHelper.versions.last;
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(db.schemaVersion, latest);
    await db.validateDatabaseSchema();
  });

  test('the snapshot of the current version matches the tables', () async {
    final schema = await verifier.schemaAt(GeneratedHelper.versions.last);
    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, db.schemaVersion);
  });

  group('migrations', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            addTearDown(db.close);

            await verifier.migrateAndValidate(db, toVersion);
          });
        }
      });
    }
  });
}
