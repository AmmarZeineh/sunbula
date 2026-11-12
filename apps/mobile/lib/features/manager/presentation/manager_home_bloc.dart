import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';

sealed class ManagerHomeEvent {
  const ManagerHomeEvent();
}

/// Load, or load again (pull to refresh, retry, back from a change).
/// [done] completes when the load is over.
final class ManagerHomeLoaded extends ManagerHomeEvent {
  const ManagerHomeLoaded({this.done});

  final Completer<void>? done;
}

sealed class ManagerHomeState {
  const ManagerHomeState();
}

final class ManagerHomeLoading extends ManagerHomeState {
  const ManagerHomeLoading();
}

/// The circles could not be loaded.
final class ManagerHomeFailed extends ManagerHomeState {
  const ManagerHomeFailed(this.error);

  final ManagerError error;
}

final class ManagerHomeReady extends ManagerHomeState {
  const ManagerHomeReady({required this.overview, required this.attention});

  final MosqueOverview overview;

  /// Null when it could not be loaded; the circles show anyway.
  final NeedsAttention? attention;

  int get studentCount =>
      overview.circles.fold(0, (sum, circle) => sum + circle.studentCount);
}

/// The manager's home: the mosque's circles this month and what needs
/// follow-up. A reload keeps what is shown until it answers; a failed one
/// keeps it too.
class ManagerHomeBloc extends Bloc<ManagerHomeEvent, ManagerHomeState> {
  ManagerHomeBloc({required this._repository, required this._mosqueId})
    : super(const ManagerHomeLoading()) {
    on<ManagerHomeLoaded>(_load);
  }

  final ManagerRepository _repository;
  final String _mosqueId;

  Future<void> _load(
    ManagerHomeLoaded event,
    Emitter<ManagerHomeState> emit,
  ) async {
    try {
      final attention = _repository
          .attention(_mosqueId)
          .then<NeedsAttention?>((value) => value)
          .catchError((Object _) => null);
      final overview = await _repository.overview(_mosqueId);
      emit(ManagerHomeReady(overview: overview, attention: await attention));
    } on ManagerError catch (error) {
      if (state is! ManagerHomeReady) {
        emit(ManagerHomeFailed(error));
      }
      if (event.done != null) {
        event.done!.completeError(error);
        return;
      }
    }
    event.done?.complete();
  }
}
