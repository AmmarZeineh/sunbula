import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/time/damascus_clock.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/student_record_repository.dart';
import 'student_record_event.dart';
import 'student_record_state.dart';

export 'student_record_event.dart';
export 'student_record_state.dart';

/// One student's record: loads it, and loads it again on request. A refresh
/// that fails while the record is on screen keeps the record.
class StudentRecordBloc extends Bloc<StudentRecordEvent, StudentRecordState> {
  StudentRecordBloc({
    required this._repository,
    required this._studentId,
    required this._mushaf,
    required this._clock,
  }) : super(const StudentRecordLoading()) {
    // A mushaf that fails before the record asks for it is handled there.
    _mushaf.ignore();
    on<StudentRecordStarted>((event, emit) => _load(emit, null));
    // One load at a time: a refresh asked while one runs waits its turn.
    on<StudentRecordRefreshed>((event, emit) => _load(emit, event.done));
    on<PaperAdded>(
      (event, emit) => _change(
        emit,
        () => _repository.addPaper(_studentId, event.portions),
        event.done,
      ),
    );
    on<PaperRemoved>(
      (event, emit) => _change(
        emit,
        () => _repository.removePaper(event.entryId),
        event.done,
      ),
    );
  }

  final StudentRecordRepository _repository;
  final String _studentId;
  final Future<MushafRepository> _mushaf;
  final DamascusClock _clock;

  /// Completes when the load running now ends.
  Completer<void>? _running;

  /// Saves a change to the paper sheet with [save], then loads the record
  /// again to show it. A reload that fails leaves the record as it was.
  Future<void> _change(
    Emitter<StudentRecordState> emit,
    Future<void> Function() save,
    Completer<RecordError?> done,
  ) async {
    try {
      await save();
    } on RecordError catch (error) {
      done.complete(error);
      return;
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'student record',
          context: ErrorDescription('while changing a paper sheet portion'),
        ),
      );
      done.complete(const RecordUnexpected());
      return;
    }
    // Saved: the record is reloaded before the change is reported, so
    // what the screen shows next includes it. A reload that fails keeps
    // the record on screen; the change is still saved.
    await _load(emit, null);
    done.complete(null);
  }

  Future<void> _load(
    Emitter<StudentRecordState> emit,
    Completer<RecordError?>? done,
  ) async {
    // One load at a time: a refresh asked while one runs waits its turn.
    for (var running = _running; running != null; running = _running) {
      await running.future;
    }
    final turn = _running = Completer<void>();
    final before = state;
    try {
      final mushaf = await _mushaf;
      final record = await _repository.load(_studentId);
      final loaded = StudentRecordLoaded(
        record: record,
        mushaf: mushaf,
        today: _clock.today(),
      );
      // The phone's copy answers when the server cannot be reached.
      final stillStale = loaded.cachedAt != null;
      if (before is StudentRecordLoaded &&
          before.cachedAt == null &&
          stillStale) {
        // Fresh data on screen: the older copy does not replace it.
        done?.complete(const RecordOffline());
        return;
      }
      emit(loaded);
      done?.complete(stillStale ? const RecordOffline() : null);
    } on RecordError catch (error) {
      if (before is! StudentRecordLoaded) {
        emit(StudentRecordFailed(error));
      }
      done?.complete(error);
    } catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'student record',
          context: ErrorDescription('while loading a student\'s record'),
        ),
      );
      if (before is! StudentRecordLoaded) {
        emit(const StudentRecordFailed(RecordUnexpected()));
      }
      done?.complete(const RecordUnexpected());
    } finally {
      _running = null;
      turn.complete();
    }
  }
}
