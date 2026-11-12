import '../../class_session/domain/recitation_grade.dart';
import '../../mushaf/domain/ayah_range.dart';
import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/word_ref.dart';

/// What the recitation screen asks of its bloc.
sealed class RecitationEvent {
  const RecitationEvent();
}

/// The teacher chose the page to start on.
final class StartPageChosen extends RecitationEvent {
  const StartPageChosen(this.page);

  final int page;
}

/// The teacher marked [word] with [type] (replacing a mark it had).
final class WordMarked extends RecitationEvent {
  const WordMarked(this.word, this.type);

  final WordRef word;
  final MistakeType type;
}

/// The teacher removed the mark of [word].
final class MarkRemoved extends RecitationEvent {
  const MarkRemoved(this.word);

  final WordRef word;
}

/// Turn to the page after the one on screen.
final class NextPageRequested extends RecitationEvent {
  const NextPageRequested();
}

/// Load the page on screen again after it failed.
final class PageRetryRequested extends RecitationEvent {
  const PageRetryRequested();
}

/// Show or hide last time's mistakes on the page.
final class PreviousToggled extends RecitationEvent {
  const PreviousToggled();
}

/// The teacher set the recited range in the summary.
final class RangeEdited extends RecitationEvent {
  const RangeEdited(this.range);

  final AyahRange range;
}

final class GradeChosen extends RecitationEvent {
  const GradeChosen(this.grade);

  final RecitationGrade grade;
}

final class NoteChanged extends RecitationEvent {
  const NoteChanged(this.text);

  final String text;
}

/// Save the recitation.
final class SaveRequested extends RecitationEvent {
  const SaveRequested();
}

/// The screen showed the dropped-marks notice; it is not shown again.
final class NoticeShown extends RecitationEvent {
  const NoticeShown();
}

/// The screen showed the failed save; it is not shown again.
final class SaveFailureShown extends RecitationEvent {
  const SaveFailureShown();
}
