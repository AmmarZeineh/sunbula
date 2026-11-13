import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/attendance_status.dart';
import '../domain/class_session.dart';
import '../domain/class_session_repository.dart';
import 'class_session_event.dart';
import 'class_session_state.dart';

export 'class_session_event.dart';
export 'class_session_state.dart';

/// Today's class of one circle: follows what the phone holds, and saves each
/// attendance mark the moment it is made (no save button; works offline).
///
/// Once the class is ended it refuses every mark, whatever the screen
/// offers, until it is opened again.
class ClassSessionBloc extends Bloc<ClassSessionEvent, ClassSessionState> {
  ClassSessionBloc({
    required this._repository,
    required this._circleId,
    required this._unsentCount,
    required this._connectivity,
    required bool initiallyOnline,
    required this._mushaf,
  }) : _online = initiallyOnline,
       super(const ClassSessionLoading()) {
    // A mushaf that fails before the class starts listening is handled
    // there, not reported as uncaught.
    _mushaf.ignore();
    on<ClassSessionStarted>(_onStarted);
    on<AttendanceMarked>(_onMarked);
    on<AllMarkedPresent>(_onAllPresent);
    on<SessionEnded>((event, emit) => _setEnded(true, emit));
    on<SessionReopened>((event, emit) => _setEnded(false, emit));
    on<ClassStepChosen>((event, emit) {
      if (state case final ClassSessionReady ready) {
        emit(ready.withStep(event.step));
      }
    });
    on<SaveFailureShown>((event, emit) {
      if (state case final ClassSessionReady ready
          when ready.saveFailure != null) {
        emit(ready.withSaveFailure(null));
      }
    });
  }

  final ClassSessionRepository _repository;
  final String _circleId;
  final Stream<int> _unsentCount;
  final Stream<bool> _connectivity;
  final Future<MushafRepository> _mushaf;

  int _unsent = 0;
  bool _online;

  /// The latest session from the phone, before [_pending] is laid over it.
  ClassSession? _latest;

  /// Marks made here that the phone's session does not show yet: saved, or
  /// being saved. Laid over every session, so a quick second tap is decided
  /// against what the teacher sees, never against a session that is a save
  /// behind (a mark would then be skipped as unchanged, or undone).
  final Map<String, AttendanceStatus> _pending = {};

  /// Ended or reopened here, while the phone's session does not say so yet:
  /// laid over every session like [_pending], so a mark made right after
  /// ending is refused at once.
  bool? _endedPending;

  Future<void> _onStarted(
    ClassSessionStarted event,
    Emitter<ClassSessionState> emit,
  ) async {
    final MushafRepository mushaf;
    try {
      mushaf = await _mushaf;
    } catch (error, stack) {
      // Without the mushaf no portion can be shown: the class is
      // unavailable, rather than a shimmer that never ends.
      _report(error, stack, 'while loading the mushaf');
      emit(const ClassSessionUnavailable());
      return;
    }
    // The three streams are followed together; the handler ends (and they
    // are cancelled) when the bloc closes. An error is reported and the
    // stream is followed on: the class shows as unavailable only while
    // nothing has loaded yet.
    await Future.wait([
      emit.forEach<ClassSession?>(
        _repository.watchToday(_circleId),
        onData: (session) => _stateFor(session, mushaf),
        onError: (error, stack) {
          _report(error, stack, 'while reading the class from the phone');
          return state is ClassSessionLoading
              ? const ClassSessionUnavailable()
              : state;
        },
      ),
      emit.forEach<int>(
        _unsentCount,
        onData: (count) {
          _unsent = count;
          return _withNetwork();
        },
        onError: (error, stack) {
          _report(error, stack, 'while counting unsent records');
          return state;
        },
      ),
      emit.forEach<bool>(
        _connectivity,
        onData: (online) {
          _online = online;
          return _withNetwork();
        },
        onError: (error, stack) {
          _report(error, stack, 'while following the connection');
          return state;
        },
      ),
    ]);
  }

  static void _report(Object error, StackTrace stack, String context) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'class session',
          context: ErrorDescription(context),
        ),
      );

  ClassSessionState _stateFor(ClassSession? phone, MushafRepository mushaf) {
    _latest = phone;
    if (phone == null) {
      _pending.clear();
      _endedPending = null;
      return const ClassSessionUnavailable();
    }
    final current = state;
    // The day rolled over with the screen open: yesterday's pending marks
    // and step belong to yesterday's class.
    final sameDay =
        current is ClassSessionReady && current.session.date == phone.date;
    if (!sameDay) {
      _pending.clear();
      _endedPending = null;
    }
    // A mark the phone now shows is no longer pending.
    final shown = {for (final s in phone.students) s.id: s.status};
    _pending.removeWhere((id, status) => shown[id] == status);
    if (_endedPending == phone.ended) {
      _endedPending = null;
    }
    final session = _overlaid(phone);
    if (current is ClassSessionReady && sameDay) {
      return ClassSessionReady(
        session: session,
        step: current.step,
        unsent: _unsent,
        online: _online,
        mushaf: mushaf,
        saveFailure: current.saveFailure,
      );
    }
    return ClassSessionReady(
      session: session,
      step: session.canEnd ? ClassStep.recitation : ClassStep.attendance,
      unsent: _unsent,
      online: _online,
      mushaf: mushaf,
      saveFailure: current is ClassSessionReady ? current.saveFailure : null,
    );
  }

  ClassSessionState _withNetwork() => switch (state) {
    final ClassSessionReady ready => ready.withNetwork(
      unsent: _unsent,
      online: _online,
    ),
    final other => other,
  };

  /// [phone] with the [_pending] marks and [_endedPending] laid over it.
  ClassSession _overlaid(ClassSession phone) {
    final ended = _endedPending ?? phone.ended;
    if (_pending.isEmpty) {
      return ended == phone.ended ? phone : phone.copyWith(ended: ended);
    }
    return phone.copyWith(
      ended: ended,
      students: [
        for (final s in phone.students)
          if (_pending[s.id] case final status?)
            SessionStudent(
              id: s.id,
              fullName: s.fullName,
              gender: s.gender,
              status: status,
              statusUnsent: true,
              lastRecitation: s.lastRecitation,
              recitedToday: s.recitedToday,
            )
          else
            s,
      ],
    );
  }

  Future<void> _onMarked(
    AttendanceMarked event,
    Emitter<ClassSessionState> emit,
  ) async {
    final latest = _latest;
    // Decided against what the teacher sees: an ended class takes no mark,
    // and a student who has recited today cannot become absent.
    if (latest == null ||
        !_overlaid(latest).canMark(event.studentId, event.status)) {
      return;
    }
    await _save({event.studentId: event.status}, emit);
  }

  Future<void> _onAllPresent(
    AllMarkedPresent event,
    Emitter<ClassSessionState> emit,
  ) async {
    final latest = _latest;
    if (latest == null ||
        state is! ClassSessionReady ||
        _overlaid(latest).ended) {
      return;
    }
    final marks = {
      for (final student in _overlaid(latest).students)
        if (student.status == null) student.id: AttendanceStatus.present,
    };
    await _save(marks, emit);
  }

  /// Saves [marks]. Everything up to the repository call runs before any
  /// wait, so marks made in quick succession are decided in order.
  Future<void> _save(
    Map<String, AttendanceStatus> marks,
    Emitter<ClassSessionState> emit,
  ) async {
    final latest = _latest;
    if (marks.isEmpty || latest == null) {
      return;
    }
    final current = state;
    if (current is! ClassSessionReady) {
      return;
    }
    // What the teacher sees now. Only marks that change it are saved (the
    // repository would queue nothing else), so every pending entry stands
    // for a queued record, and clears once the phone shows it.
    final seen = _overlaid(latest);
    final shown = {for (final s in seen.students) s.id: s.status};
    final changed = {
      for (final MapEntry(key: id, value: status) in marks.entries)
        if (shown.containsKey(id) && shown[id] != status) id: status,
    };
    if (changed.isEmpty) {
      return;
    }
    final before = {for (final id in changed.keys) id: _pending[id]};
    _pending.addAll(changed);
    emit(current.withSession(_overlaid(latest)));
    try {
      await _repository.saveAttendance(seen, changed);
    } catch (error, stack) {
      // Not saved: each mark goes back to what it replaced, unless a later
      // tap replaced it meanwhile.
      for (final MapEntry(key: id, value: status) in changed.entries) {
        if (_pending[id] != status) {
          continue;
        }
        if (before[id] case final previous?) {
          _pending[id] = previous;
        } else {
          _pending.remove(id);
        }
      }
      _report(error, stack, 'while saving attendance');
      if (state case final ClassSessionReady ready) {
        final latest = _latest;
        emit(
          (latest == null ? ready : ready.withSession(_overlaid(latest)))
              .withSaveFailure(error),
        );
      }
    }
  }

  /// Ends the class or opens it again. Shown at once; if the phone cannot
  /// keep it, the class goes back to what it was and the failure is shown.
  Future<void> _setEnded(bool ended, Emitter<ClassSessionState> emit) async {
    final latest = _latest;
    final current = state;
    if (latest == null || current is! ClassSessionReady) {
      return;
    }
    final seen = _overlaid(latest);
    if (seen.ended == ended) {
      return;
    }
    final before = _endedPending;
    _endedPending = ended;
    emit(current.withSession(_overlaid(latest)));
    try {
      await (ended ? _repository.end(seen) : _repository.reopen(seen));
    } catch (error, stack) {
      if (_endedPending == ended) {
        _endedPending = before;
      }
      _report(
        error,
        stack,
        ended ? 'while ending the class' : 'while reopening the class',
      );
      if (state case final ClassSessionReady ready) {
        final latest = _latest;
        emit(
          (latest == null ? ready : ready.withSession(_overlaid(latest)))
              .withSaveFailure(error),
        );
      }
    }
  }
}
