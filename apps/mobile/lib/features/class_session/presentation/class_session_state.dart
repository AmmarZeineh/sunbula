import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/class_session.dart';

/// The two steps of a class (owner): attendance, then the recitation queue.
enum ClassStep { attendance, recitation }

/// What the class screen shows.
sealed class ClassSessionState {
  const ClassSessionState();
}

/// Today's class is being read from the phone.
final class ClassSessionLoading extends ClassSessionState {
  const ClassSessionLoading();
}

/// The circle was never downloaded to the phone (or nobody is signed in).
final class ClassSessionUnavailable extends ClassSessionState {
  const ClassSessionUnavailable();
}

/// Today's class, ready to work on.
final class ClassSessionReady extends ClassSessionState {
  const ClassSessionReady({
    required this.session,
    required this.step,
    required this.unsent,
    required this.online,
    required this.mushaf,
    this.saveFailure,
  });

  final ClassSession session;
  final ClassStep step;

  /// Records waiting on the phone to be sent.
  final int unsent;

  final bool online;

  /// For the names of surahs in recited portions.
  final MushafRepository mushaf;

  /// Why the last save (attendance, ending or reopening) failed, until the
  /// screen has shown it.
  final Object? saveFailure;

  ClassSessionReady withStep(ClassStep step) => ClassSessionReady(
    session: session,
    step: step,
    unsent: unsent,
    online: online,
    mushaf: mushaf,
    saveFailure: saveFailure,
  );

  ClassSessionReady withSession(ClassSession session) => ClassSessionReady(
    session: session,
    step: step,
    unsent: unsent,
    online: online,
    mushaf: mushaf,
    saveFailure: saveFailure,
  );

  ClassSessionReady withNetwork({int? unsent, bool? online}) =>
      ClassSessionReady(
        session: session,
        step: step,
        unsent: unsent ?? this.unsent,
        online: online ?? this.online,
        mushaf: mushaf,
        saveFailure: saveFailure,
      );

  /// This state with [failure] to show, or none.
  ClassSessionReady withSaveFailure(Object? failure) => ClassSessionReady(
    session: session,
    step: step,
    unsent: unsent,
    online: online,
    mushaf: mushaf,
    saveFailure: failure,
  );
}
