import '../../student_record/domain/student_record.dart';

/// A recitation in the parent's list of all their children's, with whose it
/// is.
final class GuardianRecitation {
  const GuardianRecitation({
    required this.studentId,
    required this.studentName,
    required this.recitation,
  });

  final String studentId;
  final String studentName;
  final RecordedRecitation recitation;
}

/// The recitations of every child in [records] (student id → name and
/// recitations), newest first.
List<GuardianRecitation> mergedRecitations(
  Iterable<({String studentId, String studentName, StudentRecord record})>
  records,
) {
  final merged = [
    for (final (:studentId, :studentName, :record) in records)
      if (record is CurrentStudentRecord)
        for (final r in record.recitations)
          GuardianRecitation(
            studentId: studentId,
            studentName: studentName,
            recitation: r,
          ),
  ];
  merged.sort(
    (a, b) => b.recitation.recordedAt.compareTo(a.recitation.recordedAt),
  );
  return merged;
}
