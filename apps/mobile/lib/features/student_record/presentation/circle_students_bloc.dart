import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../class_session/domain/class_session.dart';
import '../../class_session/domain/class_session_repository.dart';

/// What the teacher's students tab asks of its bloc.
sealed class CircleStudentsEvent {
  const CircleStudentsEvent();
}

/// The tab opened: follow the circle's students on the phone.
final class CircleStudentsStarted extends CircleStudentsEvent {
  const CircleStudentsStarted();
}

/// What the teacher's students tab shows.
sealed class CircleStudentsState {
  const CircleStudentsState();
}

final class CircleStudentsLoading extends CircleStudentsState {
  const CircleStudentsLoading();
}

/// The circle was never downloaded to the phone (or nobody is signed in).
final class CircleStudentsUnavailable extends CircleStudentsState {
  const CircleStudentsUnavailable();
}

/// The circle's students, in roster order.
final class CircleStudentsReady extends CircleStudentsState {
  CircleStudentsReady(List<SessionStudent> students)
    : students = List.unmodifiable(students);

  final List<SessionStudent> students;
}

/// The students of one circle, from what the phone holds (works offline).
class CircleStudentsBloc
    extends Bloc<CircleStudentsEvent, CircleStudentsState> {
  CircleStudentsBloc({required this._repository, required this._circleId})
    : super(const CircleStudentsLoading()) {
    on<CircleStudentsStarted>(
      (event, emit) => emit.forEach<ClassSession?>(
        _repository.watchToday(_circleId),
        onData: (session) => session == null
            ? const CircleStudentsUnavailable()
            : CircleStudentsReady(session.students),
        onError: (error, stack) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'student record',
              context: ErrorDescription('while reading the circle\'s students'),
            ),
          );
          return state is CircleStudentsLoading
              ? const CircleStudentsUnavailable()
              : state;
        },
      ),
    );
  }

  final ClassSessionRepository _repository;
  final String _circleId;
}
