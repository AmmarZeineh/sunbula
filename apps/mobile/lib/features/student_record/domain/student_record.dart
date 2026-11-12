import '../../../core/domain/local_date.dart';
import '../../class_session/domain/attendance_status.dart';
import '../../class_session/domain/recitation_grade.dart';
import '../../class_session/domain/student_gender.dart';
import '../../mushaf/domain/ayah_range.dart';
import '../../recitation/domain/recitation_record.dart';

/// How much of a page, surah or juz is memorized.
enum Coverage {
  full('FULL'),
  partial('PARTIAL'),
  none('NONE');

  const Coverage(this.wireName);

  /// The name the API uses.
  final String wireName;

  /// The coverage named [wireName], or null for one this app does not know.
  static Coverage? fromWire(Object? wireName) {
    for (final value in values) {
      if (value.wireName == wireName) {
        return value;
      }
    }
    return null;
  }
}

/// What a student has memorized, counted by the server from the passing
/// recitations and the portions entered from their paper sheet.
final class StudentProgress {
  StudentProgress({
    required this.memorizedWords,
    required this.totalWords,
    required this.percent,
    required List<Coverage> pages,
    required List<Coverage> surahs,
    required this.appWords,
    required this.paperWords,
  }) : pages = List.unmodifiable(pages),
       surahs = List.unmodifiable(surahs);

  final int memorizedWords;
  final int totalWords;

  /// 0 to 100.
  final double percent;

  /// Each mushaf page, page 1 first (604).
  final List<Coverage> pages;

  /// Each surah, Al-Fatiha first (114).
  final List<Coverage> surahs;

  /// Words memorized by recitations in the app.
  final int appWords;

  /// Words memorized according to the paper sheet.
  final int paperWords;

  /// Pages memorized completely.
  int get fullPages => pages.where((p) => p == Coverage.full).length;

  /// Surahs memorized completely.
  int get fullSurahs => surahs.where((s) => s == Coverage.full).length;
}

/// The kind of portion entered from a student's paper sheet.
enum PaperKind {
  juz('JUZ'),
  surah('SURAH');

  const PaperKind(this.wireName);

  final String wireName;

  static PaperKind? fromWire(Object? wireName) {
    for (final value in values) {
      if (value.wireName == wireName) {
        return value;
      }
    }
    return null;
  }
}

/// A portion the student memorized before the app, from their paper sheet
/// (shown as "من الورق", apart from the recitations).
///
/// Two portions are equal when they name the same juz or surah, whatever
/// their [entryId].
final class PaperPortion {
  const PaperPortion(this.kind, this.number, {this.entryId});

  final PaperKind kind;

  /// The juz (1 to 30) or surah (1 to 114).
  final int number;

  /// The server's entry for it, to withdraw it; null for one not saved yet.
  final String? entryId;

  @override
  bool operator ==(Object other) =>
      other is PaperPortion && other.kind == kind && other.number == number;

  @override
  int get hashCode => Object.hash(kind, number);

  @override
  String toString() => 'PaperPortion(${kind.wireName} $number)';
}

/// One of a student's parents.
final class Guardian {
  const Guardian({required this.name, required this.phone});

  /// Null until they set it.
  final String? name;
  final String phone;
}

/// One recitation of a student as their record shows it, sent or still on
/// the phone.
final class RecordedRecitation {
  RecordedRecitation({
    required this.id,
    required this.range,
    required List<int> pages,
    required this.grade,
    required this.note,
    required List<RecitationMistake> mistakes,
    required this.recordedAt,
    required this.unsent,
  }) : pages = List.unmodifiable(pages),
       mistakes = List.unmodifiable(mistakes);

  /// The server's id, or null while [unsent].
  final String? id;

  /// What was recited, first ayah to last.
  final AyahRange range;

  /// The mushaf pages it covers, in order.
  final List<int> pages;

  /// Null for a grade this app does not know.
  final RecitationGrade? grade;

  /// The teacher's note, or null.
  final String? note;

  /// In mushaf order; those of a kind this app does not know are left out.
  final List<RecitationMistake> mistakes;

  /// When it was recorded (UTC).
  final DateTime recordedAt;

  /// Still waiting on the phone to be sent.
  final bool unsent;
}

/// A student's attendance at one class.
final class AttendanceDay {
  const AttendanceDay({
    required this.date,
    required this.status,
    required this.extra,
  });

  /// The class's Damascus date.
  final LocalDate date;
  final AttendanceStatus status;

  /// A class added outside the circle's days.
  final bool extra;
}

/// One page of a student's recitations, newest first.
final class RecitationPage {
  RecitationPage({required List<RecordedRecitation> items, required this.next})
    : items = List.unmodifiable(items);

  final List<RecordedRecitation> items;

  /// Where the next page starts, or null on the last one.
  final String? next;
}

/// What the signed-in person may see of a student.
sealed class StudentRecord {
  const StudentRecord({
    required this.studentId,
    required this.fullName,
    required this.active,
  });

  final String studentId;
  final String fullName;

  /// Still enrolled; false once deactivated.
  final bool active;
}

/// The view of a mosque the student only used to attend: who they are and
/// whether they are still enrolled anywhere, nothing more (no progress, no
/// parents, no records).
final class HistoryStudentRecord extends StudentRecord {
  const HistoryStudentRecord({
    required super.studentId,
    required super.fullName,
    required super.active,
  });
}

/// The full record: what a parent, the teacher and the manager see.
final class CurrentStudentRecord extends StudentRecord {
  CurrentStudentRecord({
    required super.studentId,
    required super.fullName,
    required super.active,
    required this.gender,
    required this.since,
    required List<Guardian> guardians,
    required this.progress,
    required List<PaperPortion> paper,
    required List<RecordedRecitation> recitations,
    required this.moreRecitations,
    required List<AttendanceDay>? attendance,
    required this.cachedAt,
  }) : guardians = List.unmodifiable(guardians),
       paper = List.unmodifiable(paper),
       recitations = List.unmodifiable(recitations),
       attendance = attendance == null ? null : List.unmodifiable(attendance);

  /// Null for a student added before it was asked: the copy is neutral.
  final StudentGender? gender;

  /// When the student was added, or null when unknown.
  final DateTime? since;

  /// Empty when read from the phone's copy, which does not keep them.
  final List<Guardian> guardians;

  /// Null when the phone's copy has none.
  final StudentProgress? progress;

  /// The active portions from the paper sheet; empty when read from the
  /// phone's copy.
  final List<PaperPortion> paper;

  /// The latest recitations, newest first, the ones still on the phone
  /// included.
  final List<RecordedRecitation> recitations;

  /// Older recitations than [recitations] exist ("الكل").
  final bool moreRecitations;

  /// This month's classes, oldest first; null when read from the phone's
  /// copy.
  final List<AttendanceDay>? attendance;

  /// When the phone's copy was fetched (UTC), for "آخر تحديث", or null when
  /// the record came from the server just now.
  final DateTime? cachedAt;

  /// The newest recitation recorded on Damascus [today], or null.
  RecordedRecitation? recitedOn(
    LocalDate today,
    LocalDate Function(DateTime utc) dateOf,
  ) {
    for (final r in recitations) {
      if (dateOf(r.recordedAt) == today) {
        return r;
      }
    }
    return null;
  }
}
