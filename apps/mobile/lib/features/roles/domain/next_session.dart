import '../../../core/domain/local_date.dart';

/// When a circle meets next, counted from a day.
final class NextSession {
  const NextSession({required this.daysAhead, required this.weekday});

  /// 0 for today, 1 for tomorrow, up to 6.
  final int daysAhead;

  /// The day of the week it falls on, 0 = Sunday to 6 = Saturday (the API's
  /// numbering).
  final int weekday;

  @override
  bool operator ==(Object other) =>
      other is NextSession &&
      other.daysAhead == daysAhead &&
      other.weekday == weekday;

  @override
  int get hashCode => Object.hash(daysAhead, weekday);

  @override
  String toString() => 'NextSession(+$daysAhead, day $weekday)';
}

/// The first class day on or after [today] (a Damascus date) for a circle
/// that meets on [scheduleDays] (0 = Sunday to 6 = Saturday). Today counts
/// when it is a class day. Null when the circle has no class days.
NextSession? nextSession(List<int> scheduleDays, LocalDate today) {
  // LocalDate counts Monday = 1 to Sunday = 7; the API, Sunday = 0.
  final todayIndex = today.weekday % DateTime.daysPerWeek;
  for (var ahead = 0; ahead < DateTime.daysPerWeek; ahead++) {
    final weekday = (todayIndex + ahead) % DateTime.daysPerWeek;
    if (scheduleDays.contains(weekday)) {
      return NextSession(daysAhead: ahead, weekday: weekday);
    }
  }
  return null;
}
