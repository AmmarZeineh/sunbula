import '../../../core/domain/local_date.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/student_record.dart';
import '../domain/student_record_repository.dart';

/// What a student's record screen shows.
sealed class StudentRecordState {
  const StudentRecordState();
}

/// The record is loading.
final class StudentRecordLoading extends StudentRecordState {
  const StudentRecordLoading();
}

/// The record could not be loaded and nothing is saved on the phone.
final class StudentRecordFailed extends StudentRecordState {
  const StudentRecordFailed(this.error);

  final RecordError error;
}

/// The record, from the server or (when [StudentRecord] is a current one
/// with `cachedAt`) from the phone's copy.
final class StudentRecordLoaded extends StudentRecordState {
  const StudentRecordLoaded({
    required this.record,
    required this.mushaf,
    required this.today,
  });

  final StudentRecord record;

  /// For surah names and the juz.
  final MushafRepository mushaf;

  /// The Damascus date the record was loaded on.
  final LocalDate today;

  /// When the phone's copy was fetched, if this is the phone's copy.
  DateTime? get cachedAt => switch (record) {
    CurrentStudentRecord(:final cachedAt) => cachedAt,
    HistoryStudentRecord() => null,
  };
}
