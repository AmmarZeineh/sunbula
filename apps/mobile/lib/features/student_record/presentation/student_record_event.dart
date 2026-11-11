import 'dart:async';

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
