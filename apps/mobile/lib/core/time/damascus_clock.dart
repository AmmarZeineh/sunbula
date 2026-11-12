import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/local_date.dart';

/// The app's clock. "Today", session dates and month boundaries are Damascus
/// dates whatever zone the device is set to; instants sent to the API are UTC.
class DamascusClock {
  /// [now] is the source of the current instant (the device clock by default).
  DamascusClock({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;

  DateTime nowUtc() => _now().toUtc();

  LocalDate today() => dateOf(nowUtc());

  /// The Damascus calendar date at the instant [utc] (any zone is accepted;
  /// only the instant matters).
  LocalDate dateOf(DateTime utc) {
    final local = damascusTime(utc);
    return LocalDate(local.year, local.month, local.day);
  }
}

/// The Damascus wall-clock time at [instant], from the tz database (Syria has
/// kept UTC+3 all year since October 2022; earlier dates had summer time).
tz.TZDateTime damascusTime(DateTime instant) =>
    tz.TZDateTime.from(instant, _damascus);

final tz.Location _damascus = () {
  if (!tz.timeZoneDatabase.isInitialized) {
    tzdata.initializeTimeZones();
  }
  return tz.getLocation('Asia/Damascus');
}();
