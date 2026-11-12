import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/mushaf_page.dart';
import '../../mushaf/domain/word_ref.dart';
import '../domain/recitation_draft.dart';

/// What the recitation screen shows.
sealed class RecitationState {
  const RecitationState();
}

/// The teacher has not chosen the page to start on yet.
final class RecitationPicking extends RecitationState {
  const RecitationPicking();
}

/// A recitation being recorded.
final class RecitationInProgress extends RecitationState {
  const RecitationInProgress({
    required this.draft,
    this.page,
    this.pageFailed = false,
    this.previous = const {},
    this.showPrevious = true,
    this.saving = false,
    this.droppedNotice,
    this.saveFailure,
    this.saved = false,
  });

  final RecitationDraft draft;

  /// The page on screen, or null while it loads or after it failed.
  final MushafPage? page;

  /// The page on screen could not be loaded.
  final bool pageFailed;

  /// The student's mistakes the last time they recited the page on screen.
  final Map<WordRef, MistakeType> previous;

  /// Whether [previous] is drawn on the page.
  final bool showPrevious;

  final bool saving;

  /// How many marks the last range edit removed, until the screen has shown
  /// the notice; null when none.
  final int? droppedNotice;

  /// Why the last save failed, until the screen has shown it.
  final Object? saveFailure;

  /// The recitation is saved; the screen goes back to the class.
  final bool saved;

  static const Object _keep = Object();

  RecitationInProgress copyWith({
    RecitationDraft? draft,
    Object? page = _keep,
    bool? pageFailed,
    Map<WordRef, MistakeType>? previous,
    bool? showPrevious,
    bool? saving,
    Object? droppedNotice = _keep,
    Object? saveFailure = _keep,
    bool? saved,
  }) => RecitationInProgress(
    draft: draft ?? this.draft,
    page: identical(page, _keep) ? this.page : page as MushafPage?,
    pageFailed: pageFailed ?? this.pageFailed,
    previous: previous ?? this.previous,
    showPrevious: showPrevious ?? this.showPrevious,
    saving: saving ?? this.saving,
    droppedNotice: identical(droppedNotice, _keep)
        ? this.droppedNotice
        : droppedNotice as int?,
    saveFailure: identical(saveFailure, _keep) ? this.saveFailure : saveFailure,
    saved: saved ?? this.saved,
  );
}
