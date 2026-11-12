/// The overall grade of a recitation.
enum RecitationGrade {
  excellent('EXCELLENT'),
  veryGood('VERY_GOOD'),
  good('GOOD'),
  repeat('REPEAT');

  const RecitationGrade(this.wireName);

  /// The name the API uses.
  final String wireName;

  /// The grade named [wireName], or null for one this app does not know.
  static RecitationGrade? fromWire(Object? wireName) {
    for (final grade in values) {
      if (grade.wireName == wireName) {
        return grade;
      }
    }
    return null;
  }
}
