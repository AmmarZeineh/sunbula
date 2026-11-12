import 'dart:async';

import '../domain/student_record.dart';
import '../domain/student_record_repository.dart';

/// What a student's record screen asks of its bloc.
sealed class StudentRecordEvent {
  const StudentRecordEvent();
}

/// The screen opened: load the record.
final class StudentRecordStarted extends StudentRecordEvent {
  const StudentRecordStarted();
}

/// Load the record again (pull to refresh, the stale card's "تحديث", the
/// failure view's retry). [done] completes with why it failed, or null: the
/// record then shows what it could load. A failed refresh keeps the record
/// on screen.
final class StudentRecordRefreshed extends StudentRecordEvent {
  const StudentRecordRefreshed({this.done});

  final Completer<RecordError?>? done;
}

/// Record [portions] from the student's paper sheet, then load the record
/// again. [done] completes with why the portions were not saved, or null
/// once they were (even if the reload after it failed).
final class PaperAdded extends StudentRecordEvent {
  PaperAdded(List<PaperPortion> portions, {required this.done})
    : portions = List.unmodifiable(portions);

  final List<PaperPortion> portions;
  final Completer<RecordError?> done;
}

/// Withdraw the paper entry [entryId], then load the record again. [done]
/// completes as for [PaperAdded].
final class PaperRemoved extends StudentRecordEvent {
  const PaperRemoved(this.entryId, {required this.done});

  final String entryId;
  final Completer<RecordError?> done;
}
