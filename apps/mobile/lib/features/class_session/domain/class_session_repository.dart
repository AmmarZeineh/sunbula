import 'attendance_status.dart';
import 'class_session.dart';

/// The class screen's data: what the phone holds for today, with what is
/// still waiting to be sent laid over it, so it works with no network.
abstract interface class ClassSessionRepository {
  /// Today's class (Damascus) for [circleId], again on every change. Null
  /// while the circle's roster has never been fetched, or nobody is signed
  /// in.
  Stream<ClassSession?> watchToday(String circleId);

  /// Queues [marks] (student id → status) for [session]'s day. Only marks
  /// that change a student's status are sent, each as a new record; with
  /// none, nothing is queued.
  Future<void> saveAttendance(
    ClassSession session,
    Map<String, AttendanceStatus> marks,
  );
}
