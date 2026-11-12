import 'student_record.dart';

/// Why a student's record could not be read.
sealed class RecordError implements Exception {
  const RecordError();
}

/// The server could not be reached, and the phone has no copy.
final class RecordOffline extends RecordError {
  const RecordOffline();

  @override
  bool operator ==(Object other) => other is RecordOffline;

  @override
  int get hashCode => (RecordOffline).hashCode;
}

/// The server refused, with its error [code] (such as `NOT_ALLOWED` or
/// `STUDENT_NOT_FOUND`).
final class RecordRefused extends RecordError {
  const RecordRefused(this.code);

  final String code;

  @override
  bool operator ==(Object other) =>
      other is RecordRefused && other.code == code;

  @override
  int get hashCode => code.hashCode;
}

/// Anything else, such as an answer that could not be read.
final class RecordUnexpected extends RecordError {
  const RecordUnexpected();

  @override
  bool operator ==(Object other) => other is RecordUnexpected;

  @override
  int get hashCode => (RecordUnexpected).hashCode;
}

/// A student's record, from the server, or from the phone's copy when the
/// server cannot be reached. Every call throws a [RecordError] on failure.
abstract interface class StudentRecordRepository {
  /// The record of [studentId], with this month's attendance and the latest
  /// recitations.
  Future<StudentRecord> load(String studentId);

  /// A page of [studentId]'s recitations, newest first, starting at [after]
  /// (a [RecitationPage.next]), or the first page.
  Future<RecitationPage> recitations(String studentId, {String? after});

  /// One recitation, as a notification opens it.
  Future<RecordedRecitation> recitation(String studentId, String recitationId);

  /// [studentId]'s classes in [month] of [year], oldest first.
  Future<List<AttendanceDay>> attendance(
    String studentId, {
    required int year,
    required int month,
  });

  /// Records [portions] (whole juz or surahs) as memorized by [studentId]
  /// before the app, from their paper sheet. One already recorded adds
  /// nothing, so a retry is safe. Needs the server.
  Future<void> addPaper(String studentId, List<PaperPortion> portions);

  /// Withdraws the paper entry [entryId]: it no longer counts as memorized.
  /// Withdrawing it again does nothing. Needs the server.
  Future<void> removePaper(String entryId);
}
