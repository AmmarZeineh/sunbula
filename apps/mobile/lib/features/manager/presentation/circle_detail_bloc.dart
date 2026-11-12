import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../class_session/domain/class_session.dart';
import '../../class_session/domain/class_session_repository.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/circle_following.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';

sealed class CircleDetailEvent {
  const CircleDetailEvent();
}

/// The screen opened: fetch the circle and follow its class.
final class CircleDetailStarted extends CircleDetailEvent {
  const CircleDetailStarted();
}

/// Fetch again (back from a change, pull to refresh, retry). [done]
/// completes when it is over, with the error if it failed.
final class CircleDetailReloaded extends CircleDetailEvent {
  const CircleDetailReloaded({this.done});

  final Completer<void>? done;
}

final class _SessionChanged extends CircleDetailEvent {
  const _SessionChanged(this.session);

  final ClassSession? session;
}

/// A managed circle: its settings from the server, and its class today
/// from the phone (which keeps it, so it can be recorded offline).
final class CircleDetailState {
  const CircleDetailState({
    this.circle,
    this.session,
    this.sessionLoaded = false,
    this.error,
    this.mushaf,
  });

  /// Null until fetched.
  final Circle? circle;

  /// Today's class as the phone holds it; null when it holds none.
  final ClassSession? session;

  /// The phone has answered whether it holds the class.
  final bool sessionLoaded;

  /// Why the last fetch failed, while there is nothing to show instead.
  final ManagerError? error;

  /// For the recitations' surah names; null until read.
  final MushafRepository? mushaf;

  CircleDetailState copyWith({
    Circle? circle,
    ClassSession? session,
    bool clearSession = false,
    bool? sessionLoaded,
    ManagerError? error,
    bool clearError = false,
    MushafRepository? mushaf,
  }) => CircleDetailState(
    circle: circle ?? this.circle,
    session: clearSession ? null : session ?? this.session,
    sessionLoaded: sessionLoaded ?? this.sessionLoaded,
    error: clearError ? null : error ?? this.error,
    mushaf: mushaf ?? this.mushaf,
  );
}

class CircleDetailBloc extends Bloc<CircleDetailEvent, CircleDetailState> {
  CircleDetailBloc({
    required this._repository,
    required this._following,
    required this._sessions,
    required this._mushaf,
    required this._mosqueId,
    required this._circleId,
  }) : super(const CircleDetailState()) {
    on<CircleDetailStarted>(_start);
    on<CircleDetailReloaded>((event, emit) => _fetch(emit, event.done));
    on<_SessionChanged>(
      (event, emit) => emit(
        state.copyWith(
          session: event.session,
          clearSession: event.session == null,
          sessionLoaded: true,
        ),
      ),
    );
  }

  final ManagerRepository _repository;
  final CircleFollowing _following;
  final ClassSessionRepository _sessions;
  final Future<MushafRepository> _mushaf;
  final String _mosqueId;
  final String _circleId;

  StreamSubscription<ClassSession?>? _watch;

  Future<void> _start(
    CircleDetailStarted event,
    Emitter<CircleDetailState> emit,
  ) async {
    _watch = _sessions
        .watchToday(_circleId)
        .listen((session) => add(_SessionChanged(session)));
    final mushaf = _mushaf.then<MushafRepository?>(
      (m) => m,
      onError: (_) {
        return null;
      },
    );
    await _fetch(emit, null);
    final read = await mushaf;
    if (read != null) {
      emit(state.copyWith(mushaf: read));
    }
  }

  /// The circle's settings and a fresh copy of its class. What the phone
  /// already holds stays shown when this fails.
  Future<void> _fetch(
    Emitter<CircleDetailState> emit,
    Completer<void>? done,
  ) async {
    final following = _following
        .follow(_circleId)
        .then<ManagerError?>((_) => null, onError: _errorOf);
    Circle? circle;
    ManagerError? error;
    try {
      final circles = await _repository.circles(_mosqueId);
      circle = circles.where((c) => c.id == _circleId).firstOrNull;
      if (circle == null) {
        error = const ManagerRefused('CIRCLE_NOT_FOUND');
      }
    } on ManagerError catch (e) {
      error = e;
    }
    error ??= await following;
    if (error == null) {
      emit(state.copyWith(circle: circle, clearError: true));
      done?.complete();
      return;
    }
    // Nothing to show: say why. Otherwise what is shown stays.
    final shown = circle ?? state.circle;
    emit(
      state.copyWith(
        circle: circle,
        error: shown == null ? error : null,
        clearError: shown != null,
      ),
    );
    done?.completeError(error);
  }

  static ManagerError _errorOf(Object error) =>
      error is ManagerError ? error : const ManagerUnexpected();

  @override
  Future<void> close() async {
    await _watch?.cancel();
    return super.close();
  }
}
