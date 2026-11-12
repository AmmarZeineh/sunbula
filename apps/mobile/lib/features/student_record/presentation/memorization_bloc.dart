import 'package:flutter_bloc/flutter_bloc.dart';

import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/juz_progress.dart';
import '../domain/student_record.dart';
import '../domain/surah_status.dart';

/// What the memorization screen asks of its bloc.
sealed class MemorizationEvent {
  const MemorizationEvent();
}

/// The student tapped juz [juz]; tapping the open one closes it.
final class JuzTapped extends MemorizationEvent {
  const JuzTapped(this.juz);

  final int juz;
}

/// The record changed (it was loaded again after a paper sheet change):
/// show it, keeping the opened juz.
final class MemorizationRecordChanged extends MemorizationEvent {
  const MemorizationRecordChanged(this.record);

  /// Must have [CurrentStudentRecord.progress].
  final CurrentStudentRecord record;
}

/// The thirty juz and the one opened.
final class MemorizationState {
  MemorizationState({
    required List<JuzProgress> juz,
    required this.selected,
    required List<SurahProgress> surahs,
  }) : juz = List.unmodifiable(juz),
       surahs = List.unmodifiable(surahs);

  final List<JuzProgress> juz;

  /// The opened juz (1 to 30), or null.
  final int? selected;

  /// The opened juz's surahs; empty while none is open.
  final List<SurahProgress> surahs;

  JuzProgress? get selectedJuz => selected == null ? null : juz[selected! - 1];
}

/// A student's memorization by juz: the arches, and the surahs of the one
/// tapped.
class MemorizationBloc extends Bloc<MemorizationEvent, MemorizationState> {
  /// [record] must have [CurrentStudentRecord.progress].
  MemorizationBloc({
    required CurrentStudentRecord record,
    required MushafRepository mushaf,
  }) : _record = record,
       _mushaf = mushaf,
       super(
         MemorizationState(
           juz: juzProgress(record.progress!, record.paper, mushaf),
           selected: null,
           surahs: const [],
         ),
       ) {
    on<JuzTapped>(_onTapped);
    on<MemorizationRecordChanged>(_onRecordChanged);
  }

  CurrentStudentRecord _record;
  final MushafRepository _mushaf;

  List<SurahProgress> _surahsOf(JuzProgress juz) => juzSurahs(
    juz: juz,
    progress: _record.progress!,
    paper: _record.paper,
    recitations: _record.recitations,
    mushaf: _mushaf,
  );

  void _onRecordChanged(
    MemorizationRecordChanged event,
    Emitter<MemorizationState> emit,
  ) {
    if (event.record.progress == null) {
      return;
    }
    _record = event.record;
    final juz = juzProgress(_record.progress!, _record.paper, _mushaf);
    final selected = state.selected;
    emit(
      MemorizationState(
        juz: juz,
        selected: selected,
        surahs: selected == null ? const [] : _surahsOf(juz[selected - 1]),
      ),
    );
  }

  void _onTapped(JuzTapped event, Emitter<MemorizationState> emit) {
    if (event.juz < 1 || event.juz > state.juz.length) {
      return;
    }
    if (state.selected == event.juz) {
      emit(MemorizationState(juz: state.juz, selected: null, surahs: const []));
      return;
    }
    emit(
      MemorizationState(
        juz: state.juz,
        selected: event.juz,
        surahs: _surahsOf(state.juz[event.juz - 1]),
      ),
    );
  }
}
