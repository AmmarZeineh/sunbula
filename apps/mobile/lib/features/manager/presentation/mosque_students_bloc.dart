import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';

sealed class MosqueStudentsEvent {
  const MosqueStudentsEvent();
}

/// Load, or load again. [done] completes when it is over, with the error
/// if it failed.
final class MosqueStudentsLoaded extends MosqueStudentsEvent {
  const MosqueStudentsLoaded({this.done});

  final Completer<void>? done;
}

/// The search box changed.
final class MosqueStudentsSearched extends MosqueStudentsEvent {
  const MosqueStudentsSearched(this.query);

  final String query;
}

/// A circle chip was chosen; null for "الكل".
final class MosqueStudentsFiltered extends MosqueStudentsEvent {
  const MosqueStudentsFiltered(this.circleId);

  final String? circleId;
}

sealed class MosqueStudentsState {
  const MosqueStudentsState();
}

final class MosqueStudentsLoading extends MosqueStudentsState {
  const MosqueStudentsLoading();
}

final class MosqueStudentsFailed extends MosqueStudentsState {
  const MosqueStudentsFailed(this.error);

  final ManagerError error;
}

final class MosqueStudentsReady extends MosqueStudentsState {
  MosqueStudentsReady({
    required List<MosqueStudent> students,
    required List<Circle> circles,
    this.query = '',
    this.circleId,
  }) : students = List.unmodifiable(students),
       circles = List.unmodifiable(circles);

  /// Every student of the mosque, active first, by name.
  final List<MosqueStudent> students;

  /// The active circles, for the chips.
  final List<Circle> circles;
  final String query;
  final String? circleId;

  /// [students] matching the search and the chosen circle.
  List<MosqueStudent> get shown {
    final words = _normalize(query).split(' ').where((w) => w.isNotEmpty);
    return [
      for (final student in students)
        if ((circleId == null || student.circleId == circleId) &&
            words.every(_normalize(student.fullName).contains))
          student,
    ];
  }

  String? circleNameOf(String? id) =>
      circles.where((c) => c.id == id).firstOrNull?.name;

  MosqueStudentsReady copyWith({
    String? query,
    String? circleId,
    bool clearCircle = false,
  }) => MosqueStudentsReady(
    students: students,
    circles: circles,
    query: query ?? this.query,
    circleId: clearCircle ? null : circleId ?? this.circleId,
  );

  /// Names compared without the hamza forms and taa marbuta that are typed
  /// either way (أحمد and احمد are the same search).
  static String _normalize(String text) => text
      .trim()
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll(RegExp(r'\s+'), ' ');
}

/// The manager's الطلاب tab: every student of the mosque, searchable by
/// name and filtered by circle.
class MosqueStudentsBloc
    extends Bloc<MosqueStudentsEvent, MosqueStudentsState> {
  MosqueStudentsBloc({required this._repository, required this._mosqueId})
    : super(const MosqueStudentsLoading()) {
    on<MosqueStudentsLoaded>(_load);
    on<MosqueStudentsSearched>((event, emit) {
      if (state case final MosqueStudentsReady ready) {
        emit(ready.copyWith(query: event.query));
      }
    });
    on<MosqueStudentsFiltered>((event, emit) {
      if (state case final MosqueStudentsReady ready) {
        emit(
          ready.copyWith(
            circleId: event.circleId,
            clearCircle: event.circleId == null,
          ),
        );
      }
    });
  }

  final ManagerRepository _repository;
  final String _mosqueId;

  Future<void> _load(
    MosqueStudentsLoaded event,
    Emitter<MosqueStudentsState> emit,
  ) async {
    try {
      final circlesLoading = _repository.circles(_mosqueId)
        // Awaited below; if the students fail first, its error is not lost
        // as unhandled.
        ..ignore();
      final students = await _repository.mosqueStudents(_mosqueId);
      final circles = await circlesLoading;
      students.sort((a, b) {
        if (a.active != b.active) {
          return a.active ? -1 : 1;
        }
        return a.fullName.compareTo(b.fullName);
      });
      final previous = state;
      emit(
        MosqueStudentsReady(
          students: students,
          circles: [
            for (final circle in circles)
              if (!circle.archived) circle,
          ],
          query: previous is MosqueStudentsReady ? previous.query : '',
          circleId: previous is MosqueStudentsReady ? previous.circleId : null,
        ),
      );
      event.done?.complete();
    } on ManagerError catch (error) {
      if (state is! MosqueStudentsReady) {
        emit(MosqueStudentsFailed(error));
      }
      event.done?.completeError(error);
    }
  }
}
