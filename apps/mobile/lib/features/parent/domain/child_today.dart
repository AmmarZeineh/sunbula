import '../../../core/domain/local_date.dart';
import '../../class_session/domain/attendance_status.dart';
import '../../student_record/domain/student_record.dart';

/// What a child's day looks like in the children list.
sealed class ChildToday {
  const ChildToday();
}

/// Recited today: [recitation] is the newest of today's.
final class RecitedToday extends ChildToday {
  const RecitedToday(this.recitation);

  final RecordedRecitation recitation;
}

/// Marked absent in today's class.
final class AbsentToday extends ChildToday {
  const AbsentToday();
}

/// Neither: the last recitation, whenever it was.
final class LastRecitation extends ChildToday {
  const LastRecitation(this.recitation);

  final RecordedRecitation recitation;
}

/// Nothing recited yet.
final class NothingYet extends ChildToday {
  const NothingYet();
}

/// What [record] says about the Damascus day [today]: a recitation first,
/// then an absence, then the last recitation. [dateOf] gives the Damascus
/// date of an instant.
ChildToday childToday(
  CurrentStudentRecord record,
  LocalDate today,
  LocalDate Function(DateTime utc) dateOf,
) {
  if (record.recitedOn(today, dateOf) case final recitation?) {
    return RecitedToday(recitation);
  }
  final absent =
      record.attendance?.any(
        (day) => day.date == today && day.status == AttendanceStatus.absent,
      ) ??
      false;
  if (absent) {
    return const AbsentToday();
  }
  if (record.recitations.firstOrNull case final latest?) {
    return LastRecitation(latest);
  }
  return const NothingYet();
}
