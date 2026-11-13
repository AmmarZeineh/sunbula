import '../domain/attendance_status.dart';
import 'class_session_state.dart';

/// What the class screen asks of its bloc.
sealed class ClassSessionEvent {
  const ClassSessionEvent();
}

/// The screen opened: load today's class and follow it.
final class ClassSessionStarted extends ClassSessionEvent {
  const ClassSessionStarted();
}

/// The teacher marked one student's attendance.
final class AttendanceMarked extends ClassSessionEvent {
  const AttendanceMarked(this.studentId, this.status);

  final String studentId;
  final AttendanceStatus status;
}

/// The "all present" shortcut: every student not marked yet is marked present.
final class AllMarkedPresent extends ClassSessionEvent {
  const AllMarkedPresent();
}

/// The teacher switched to [step].
final class ClassStepChosen extends ClassSessionEvent {
  const ClassStepChosen(this.step);

  final ClassStep step;
}

/// The teacher pressed "done" on the session summary: the class is ended and
/// read-only until it is opened again.
final class SessionEnded extends ClassSessionEvent {
  const SessionEnded();
}

/// The teacher confirmed opening the ended class again.
final class SessionReopened extends ClassSessionEvent {
  const SessionReopened();
}

/// The screen showed the failed save; it is not shown again.
final class SaveFailureShown extends ClassSessionEvent {
  const SaveFailureShown();
}
