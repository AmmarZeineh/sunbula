/// A calendar date with no time and no zone, such as a session date.
///
/// Plain Dart, so any layer can hold one. Prints and parses the API's
/// `YYYY-MM-DD` form.
final class LocalDate implements Comparable<LocalDate> {
  /// Throws [ArgumentError] when the date does not exist (e.g. 2026-02-29).
  LocalDate(this.year, this.month, this.day) {
    final probe = DateTime.utc(year, month, day);
    if (probe.year != year || probe.month != month || probe.day != day) {
      throw ArgumentError('No such date: $year-$month-$day');
    }
  }

  /// Parses `YYYY-MM-DD`; throws [FormatException] for anything else.
  factory LocalDate.parse(String iso) {
    final match = _isoPattern.firstMatch(iso);
    if (match == null) {
      throw FormatException('Expected YYYY-MM-DD', iso);
    }
    try {
      return LocalDate(
        int.parse(match.group(1)!),
        int.parse(match.group(2)!),
        int.parse(match.group(3)!),
      );
    } on ArgumentError {
      throw FormatException('No such date', iso);
    }
  }

  static final RegExp _isoPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  final int year;
  final int month;
  final int day;

  /// [DateTime.monday] (1) to [DateTime.sunday] (7).
  int get weekday => DateTime.utc(year, month, day).weekday;

  @override
  int compareTo(LocalDate other) => year != other.year
      ? year.compareTo(other.year)
      : month != other.month
      ? month.compareTo(other.month)
      : day.compareTo(other.day);

  @override
  bool operator ==(Object other) =>
      other is LocalDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}
