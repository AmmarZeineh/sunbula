import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/domain/local_date.dart';
import '../../../core/time/damascus_clock.dart';
import '../../auth/domain/profile.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../student_record/domain/student_record.dart';
import '../../student_record/domain/student_record_repository.dart';
import '../domain/guardian_recitation.dart';

/// What the parent's tabs ask of the children bloc.
sealed class ChildrenEvent {
  const ChildrenEvent();
}

/// The tabs opened: load every child's record, all at once.
final class ChildrenStarted extends ChildrenEvent {
  const ChildrenStarted();
}

/// Load one child's record again (a failed row's retry).
final class ChildRetried extends ChildrenEvent {
  const ChildRetried(this.studentId);

  final String studentId;
}

/// Load every child's record again (pull to refresh); [done] completes when
/// all have answered.
final class ChildrenRefreshed extends ChildrenEvent {
  const ChildrenRefreshed({this.done});

  final Completer<void>? done;
}

/// How one child's record stands.
sealed class ChildLoad {
  const ChildLoad();
}

final class ChildLoading extends ChildLoad {
  const ChildLoading();
}

final class ChildFailed extends ChildLoad {
  const ChildFailed(this.error);

  final RecordError error;
}

final class ChildLoaded extends ChildLoad {
  const ChildLoaded(this.record);

  final StudentRecord record;
}

/// One of the parent's children and how loading their record went.
final class ChildEntry {
  const ChildEntry({required this.role, required this.load});

  final GuardianRole role;
  final ChildLoad load;
}

/// The parent's children, each with their record.
final class ChildrenState {
  ChildrenState({
    required List<ChildEntry> entries,
    required this.mushaf,
    required this.today,
  }) : entries = List.unmodifiable(entries);

  final List<ChildEntry> entries;

  /// Null until the mushaf is read; rows wait on it for surah names.
  final MushafRepository? mushaf;

  /// The Damascus date the records were loaded on.
  final LocalDate today;

  /// Every loaded child's recitations, newest first.
  List<GuardianRecitation> get recitations => mergedRecitations([
    for (final entry in entries)
      if (entry.load case ChildLoaded(:final record))
        (
          studentId: entry.role.studentId,
          studentName: entry.role.studentName,
          record: record,
        ),
  ]);

  ChildrenState withEntry(ChildEntry replacement) => ChildrenState(
    entries: [
      for (final e in entries)
        e.role.studentId == replacement.role.studentId ? replacement : e,
    ],
    mushaf: mushaf,
    today: today,
  );

  ChildrenState withMushaf(MushafRepository mushaf, LocalDate today) =>
      ChildrenState(entries: entries, mushaf: mushaf, today: today);
}

/// The parent's children: loads all their records in parallel, so a child
/// that fails does not hold the others back.
class ChildrenBloc extends Bloc<ChildrenEvent, ChildrenState> {
  ChildrenBloc({
    required this._repository,
    required List<GuardianRole> children,
    required this._mushaf,
    required DamascusClock clock,
  }) : _clock = clock,
       super(
         ChildrenState(
           entries: [
             for (final role in children)
               ChildEntry(role: role, load: const ChildLoading()),
           ],
           mushaf: null,
           today: clock.today(),
         ),
       ) {
    _mushaf.ignore();
    on<ChildrenStarted>((event, emit) => _loadAll(emit));
    on<ChildrenRefreshed>((event, emit) async {
      await _loadAll(emit);
      event.done?.complete();
    });
    on<ChildRetried>(_onRetried);
  }

  final StudentRecordRepository _repository;
  final Future<MushafRepository> _mushaf;
  final DamascusClock _clock;

  Future<void> _loadAll(Emitter<ChildrenState> emit) async {
    final MushafRepository mushaf;
    try {
      mushaf = await _mushaf;
    } catch (error, stack) {
      _report(error, stack);
      emit(
        ChildrenState(
          entries: [
            for (final e in state.entries)
              ChildEntry(
                role: e.role,
                load: const ChildFailed(RecordUnexpected()),
              ),
          ],
          mushaf: null,
          today: state.today,
        ),
      );
      return;
    }
    emit(state.withMushaf(mushaf, _clock.today()));
    await Future.wait([
      for (final entry in state.entries) _loadOne(entry.role, emit),
    ]);
  }

  Future<void> _onRetried(
    ChildRetried event,
    Emitter<ChildrenState> emit,
  ) async {
    final entry = state.entries
        .where((e) => e.role.studentId == event.studentId)
        .firstOrNull;
    if (entry == null) {
      return;
    }
    emit(
      state.withEntry(ChildEntry(role: entry.role, load: const ChildLoading())),
    );
    await _loadOne(entry.role, emit);
  }

  Future<void> _loadOne(GuardianRole role, Emitter<ChildrenState> emit) async {
    // A record on screen stays when its refresh fails.
    ChildLoad? onScreen() => state.entries
        .where((e) => e.role.studentId == role.studentId)
        .firstOrNull
        ?.load;
    ChildLoad failed(RecordError error) =>
        onScreen() is ChildLoaded ? onScreen()! : ChildFailed(error);
    ChildLoad load;
    try {
      final record = await _repository.load(role.studentId);
      load = ChildLoaded(record);
      // The phone's copy does not replace a fresh record.
      final shown = onScreen();
      if (record is CurrentStudentRecord &&
          record.cachedAt != null &&
          shown is ChildLoaded &&
          shown.record is CurrentStudentRecord &&
          (shown.record as CurrentStudentRecord).cachedAt == null) {
        load = shown;
      }
    } on RecordError catch (error) {
      load = failed(error);
    } catch (error, stack) {
      _report(error, stack);
      load = failed(const RecordUnexpected());
    }
    if (!emit.isDone) {
      emit(state.withEntry(ChildEntry(role: role, load: load)));
    }
  }

  static void _report(Object error, StackTrace stack) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'parent',
          context: ErrorDescription('while loading the children\'s records'),
        ),
      );
}
