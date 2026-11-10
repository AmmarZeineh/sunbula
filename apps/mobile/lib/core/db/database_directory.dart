import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Where the phone's database lives: `db/` under the app's Application
/// Support directory, which the user never sees and, on iOS, excluded from
/// iCloud and computer backups. It holds children's names and attendance,
/// so it stays on this phone. Android keeps it out of backups through the
/// manifest (`allowBackup="false"` and `data_extraction_rules.xml`).
Future<Directory> databaseDirectory() async {
  final support = await getApplicationSupportDirectory();
  final dir = Directory('${support.path}/db');
  await dir.create(recursive: true);
  if (Platform.isIOS) {
    // Set on the directory, it covers the database and its journal files.
    // A failure is reported and the database opens all the same: a phone
    // that cannot record attendance is worse than one backup holding it.
    try {
      await _storage.invokeMethod<void>('excludeFromBackup', dir.path);
    } on Exception catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'sunbula storage',
          context: ErrorDescription('while excluding the database from backup'),
        ),
      );
    }
  }
  return dir;
}

const MethodChannel _storage = MethodChannel('sunbula/storage');
