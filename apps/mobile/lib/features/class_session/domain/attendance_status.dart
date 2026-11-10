/// A student's attendance for one class day.
enum AttendanceStatus {
  present('PRESENT', attended: true),
  late('LATE', attended: true),
  absent('ABSENT', attended: false),
  excused('EXCUSED', attended: false);

  const AttendanceStatus(this.wireName, {required this.attended});

  /// The name the API uses.
  final String wireName;

  /// Whether the student is in class: present or late. Only they enter the
  /// recitation queue; absent and excused count as absent.
  final bool attended;

  /// The status named [wireName], or null for one this app does not know.
  static AttendanceStatus? fromWire(Object? wireName) {
    for (final status in values) {
      if (status.wireName == wireName) {
        return status;
      }
    }
    return null;
  }
}
