import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/mushaf_page.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../mushaf/domain/word_ref.dart';
import '../domain/recitation_draft.dart';
import '../domain/recitation_repository.dart';
import 'recitation_event.dart';
import 'recitation_state.dart';

export 'recitation_event.dart';
export 'recitation_state.dart';

/// One student's recitation while the teacher records it: the pages turned
/// to, the words marked, and in the end the grade and the save.
///
/// The draft changes at once on every event; only the page and the student's
/// earlier mistakes load afterwards, and an answer is used only if its page
/// is still the one on screen.
class RecitationBloc extends Bloc<RecitationEvent, RecitationState> {
  RecitationBloc({
    required this._repository,
    required this.mushaf,
    required this._studentId,
  }) : super(const RecitationPicking()) {
    on<StartPageChosen>(_onStart);
    on<WordMarked>(
      (event, emit) => _edit(emit, (d) => d.marked(event.word, event.type)),
    );
    on<MarkRemoved>(
      (event, emit) => _edit(emit, (d) => d.unmarked(event.word)),
    );
    on<NextPageRequested>(_onNext);
    on<PageRetryRequested>(_onRetry);
    on<PreviousToggled>((event, emit) {
      if (state case final RecitationInProgress s) {
        emit(s.copyWith(showPrevious: !s.showPrevious));
      }
    });
    on<RangeEdited>(_onRange);
    on<GradeChosen>(
      (event, emit) => _edit(emit, (d) => d.withGrade(event.grade)),
    );
    on<NoteChanged>(
      (event, emit) => _edit(emit, (d) => d.withNote(event.text)),
    );
    on<SaveRequested>(_onSave);
    on<NoticeShown>((event, emit) {
      if (state case final RecitationInProgress s
          when s.droppedNotice != null) {
        emit(s.copyWith(droppedNotice: null));
      }
    });
    on<SaveFailureShown>((event, emit) {
      if (state case final RecitationInProgress s when s.saveFailure != null) {
        emit(s.copyWith(saveFailure: null));
      }
    });
  }

  final RecitationRepository _repository;
  final String _studentId;

  /// For the screen: surah names, ranges.
  final MushafRepository mushaf;

  static const int _firstPage = 1;
  static const int _lastPage = 604;

  Future<void> _onStart(
    StartPageChosen event,
    Emitter<RecitationState> emit,
  ) async {
    if (state is! RecitationPicking ||
        event.page < _firstPage ||
        event.page > _lastPage) {
      return;
    }
    emit(
      RecitationInProgress(
        draft: RecitationDraft.start(_studentId, event.page),
      ),
    );
    await _loadPage(event.page, emit);
  }

  Future<void> _onNext(
    NextPageRequested event,
    Emitter<RecitationState> emit,
  ) async {
    final current = state;
    if (current is! RecitationInProgress ||
        current.saving ||
        current.saved ||
        !current.draft.canTurnPage) {
      return;
    }
    final draft = current.draft.nextPage();
    emit(
      current.copyWith(
        draft: draft,
        page: null,
        pageFailed: false,
        previous: const {},
      ),
    );
    await _loadPage(draft.lastPage, emit);
  }

  Future<void> _onRetry(
    PageRetryRequested event,
    Emitter<RecitationState> emit,
  ) async {
    final current = state;
    if (current is! RecitationInProgress || !current.pageFailed) {
      return;
    }
    emit(current.copyWith(page: null, pageFailed: false, previous: const {}));
    await _loadPage(current.draft.lastPage, emit);
  }

  /// Loads page [number] and the student's mistakes on it. The answer is
  /// applied only if [number] is still the page on screen.
  Future<void> _loadPage(int number, Emitter<RecitationState> emit) async {
    final (page, previous) = await (
      _pageOrNull(number),
      _previousOrNone(number),
    ).wait;
    if (state case final RecitationInProgress s
        when s.draft.lastPage == number) {
      emit(
        s.copyWith(page: page, pageFailed: page == null, previous: previous),
      );
    }
  }

  Future<MushafPage?> _pageOrNull(int number) async {
    try {
      return await mushaf.page(number);
    } catch (error, stack) {
      _report(error, stack, 'while loading mushaf page $number');
      return null;
    }
  }

  Future<Map<WordRef, MistakeType>> _previousOrNone(int number) async {
    try {
      return await _repository.previousMistakes(_studentId, number);
    } catch (error, stack) {
      _report(
        error,
        stack,
        'while reading the earlier mistakes on page $number',
      );
      return const {};
    }
  }

  /// Applies [change] to the draft, unless the recitation is being saved.
  void _edit(
    Emitter<RecitationState> emit,
    RecitationDraft Function(RecitationDraft) change,
  ) {
    if (state case final RecitationInProgress s when !s.saving && !s.saved) {
      emit(s.copyWith(draft: change(s.draft)));
    }
  }

  void _onRange(RangeEdited event, Emitter<RecitationState> emit) {
    if (state case final RecitationInProgress s when !s.saving && !s.saved) {
      final edited = s.draft.withRange(event.range);
      emit(
        s.copyWith(
          draft: edited.draft,
          droppedNotice: edited.dropped > 0 ? edited.dropped : null,
        ),
      );
    }
  }

  Future<void> _onSave(
    SaveRequested event,
    Emitter<RecitationState> emit,
  ) async {
    final current = state;
    if (current is! RecitationInProgress ||
        current.saving ||
        current.saved ||
        !current.draft.canSave) {
      return;
    }
    // The record is built before any wait, so a second tap meets `saving`.
    final record = current.draft.toRecord(mushaf);
    emit(current.copyWith(saving: true));
    try {
      await _repository.save(record);
    } catch (error, stack) {
      _report(error, stack, 'while saving the recitation');
      if (state case final RecitationInProgress s) {
        emit(s.copyWith(saving: false, saveFailure: error));
      }
      return;
    }
    if (state case final RecitationInProgress s) {
      emit(s.copyWith(saving: false, saved: true));
    }
  }

  static void _report(Object error, StackTrace stack, String context) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'recitation',
          context: ErrorDescription(context),
        ),
      );
}
