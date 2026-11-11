import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/mushaf_page.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../mushaf/domain/word_ref.dart';
import '../domain/student_record.dart';
import '../domain/student_record_repository.dart';

/// What the recitation detail asks of its bloc.
sealed class RecitationDetailEvent {
  const RecitationDetailEvent();
}

/// The screen opened (or retries): load the recitation and its first page.
/// [done] completes with why it failed, or null.
final class RecitationDetailStarted extends RecitationDetailEvent {
  const RecitationDetailStarted({this.done});

  final Completer<RecordError?>? done;
}

/// Turn to the recitation's next ([forward]) or previous page.
final class RecitationDetailPageMoved extends RecitationDetailEvent {
  const RecitationDetailPageMoved({required this.forward});

  final bool forward;
}

/// What the recitation detail shows.
sealed class RecitationDetailState {
  const RecitationDetailState();
}

final class RecitationDetailLoading extends RecitationDetailState {
  const RecitationDetailLoading();
}

final class RecitationDetailFailed extends RecitationDetailState {
  const RecitationDetailFailed(this.error);

  final RecordError error;
}

/// The recitation, on one of its pages.
final class RecitationDetailReady extends RecitationDetailState {
  RecitationDetailReady({
    required this.recitation,
    required this.studentName,
    required List<int> pages,
    required this.index,
    required this.page,
    required this.mushaf,
  }) : pages = List.unmodifiable(pages);

  final RecordedRecitation recitation;

  /// Null when it could not be found out.
  final String? studentName;

  /// The mushaf pages it covers, in order.
  final List<int> pages;

  /// The position in [pages] of the page shown.
  final int index;

  final MushafPage page;
  final MushafRepository mushaf;

  bool get hasPrevious => index > 0;
  bool get hasNext => index < pages.length - 1;

  /// The recitation's mistakes that sit on [page], by word.
  Map<WordRef, MistakeMark> get marks {
    final onPage = {
      for (final line in page.lines)
        for (final word in line.words) word.ref,
    };
    return {
      for (final m in recitation.mistakes)
        if (onPage.contains(m.word)) m.word: MistakeMark(m.type),
    };
  }

  /// How many mistakes of each type are on [page].
  Map<MistakeType, int> get counts {
    final byType = <MistakeType, int>{};
    for (final mark in marks.values) {
      byType[mark.type] = (byType[mark.type] ?? 0) + 1;
    }
    return byType;
  }
}

/// One recitation with the mistakes on each of its pages. It starts from a
/// recitation the caller has, or loads one by its id.
class RecitationDetailBloc
    extends Bloc<RecitationDetailEvent, RecitationDetailState> {
  RecitationDetailBloc({
    required this._repository,
    required this._studentId,
    required this._mushaf,
    RecordedRecitation? recitation,
    String? recitationId,
    this._studentName,
  }) : assert(
         recitation != null || recitationId != null,
         'A recitation or its id.',
       ),
       _recitation = recitation,
       _recitationId = recitationId,
       super(const RecitationDetailLoading()) {
    _mushaf.ignore();
    on<RecitationDetailStarted>(_onStarted);
    on<RecitationDetailPageMoved>(_onMoved);
  }

  final StudentRecordRepository _repository;
  final String _studentId;
  final Future<MushafRepository> _mushaf;
  RecordedRecitation? _recitation;
  final String? _recitationId;
  String? _studentName;

  Future<void> _onStarted(
    RecitationDetailStarted event,
    Emitter<RecitationDetailState> emit,
  ) async {
    try {
      final mushaf = await _mushaf;
      final recitation =
          _recitation ??
          await _repository.recitation(_studentId, _recitationId!);
      _recitation = recitation;
      _studentName ??= await _nameOfStudent();
      final pages = recitation.pages.isEmpty
          ? [mushaf.pageOf(recitation.range.from)]
          : recitation.pages;
      emit(
        RecitationDetailReady(
          recitation: recitation,
          studentName: _studentName,
          pages: pages,
          index: 0,
          page: await mushaf.page(pages.first),
          mushaf: mushaf,
        ),
      );
      event.done?.complete(null);
    } on RecordError catch (error) {
      emit(RecitationDetailFailed(error));
      event.done?.complete(error);
    } catch (error, stack) {
      _report(error, stack);
      emit(const RecitationDetailFailed(RecordUnexpected()));
      event.done?.complete(const RecordUnexpected());
    }
  }

  /// The student's name for the title, or null: the title copes without.
  Future<String?> _nameOfStudent() async {
    try {
      final name = (await _repository.load(_studentId)).fullName;
      return name.isEmpty ? null : name;
    } on RecordError {
      return null;
    }
  }

  Future<void> _onMoved(
    RecitationDetailPageMoved event,
    Emitter<RecitationDetailState> emit,
  ) async {
    final current = state;
    if (current is! RecitationDetailReady) {
      return;
    }
    final index = current.index + (event.forward ? 1 : -1);
    if (index < 0 || index >= current.pages.length) {
      return;
    }
    try {
      final page = await current.mushaf.page(current.pages[index]);
      emit(
        RecitationDetailReady(
          recitation: current.recitation,
          studentName: current.studentName,
          pages: current.pages,
          index: index,
          page: page,
          mushaf: current.mushaf,
        ),
      );
    } catch (error, stack) {
      _report(error, stack);
      emit(const RecitationDetailFailed(RecordUnexpected()));
    }
  }

  static void _report(Object error, StackTrace stack) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'student record',
          context: ErrorDescription('while opening a recitation'),
        ),
      );
}
