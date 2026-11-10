/// A student's gender, for wording such as "سمّع" or "سمّعت". Students added
/// before it was asked have none and get neutral wording.
enum StudentGender {
  male('MALE'),
  female('FEMALE');

  const StudentGender(this.wireName);

  final String wireName;

  static StudentGender? fromWire(Object? wireName) {
    for (final gender in values) {
      if (gender.wireName == wireName) {
        return gender;
      }
    }
    return null;
  }
}
