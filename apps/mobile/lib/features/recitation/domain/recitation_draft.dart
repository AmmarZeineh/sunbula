import '../../class_session/domain/recitation_grade.dart';
import '../../mushaf/domain/ayah_range.dart';
import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../mushaf/domain/word_ref.dart';
import 'recitation_record.dart';

/// The longest note for the parents the API takes.
const int recitationNoteMaxLength = 1000;

/// The most mistakes one recitation may carry (the API's limit).
const int recitationMaxMistakes = 500;

/// A recitation while it is being recorded: the pages shown so far, from the
/// page the teacher opened to the last one turned to, the words marked, and
/// in the summary the grade, a note and perhaps an exact range.
///
/// Immutable; every change gives a new draft.
final class RecitationDraft {
  RecitationDraft._({
    required this.studentId,
    required this.firstPage,
    required this.lastPage,
    required Map<WordRef, MistakeType> marks,
    required this.editedRange,
    required this.grade,
    required this.note,
  }) : marks = Map.unmodifiable(marks);

  /// A recitation of [studentId] that starts on [page], the page the
  /// teacher opened (the app never suggests one). Throws a [RangeError] for
  /// a page outside 1–604.
  factory RecitationDraft.start(String studentId, int page) {
    RangeError.checkValueInInterval(page, 1, _lastMushafPage, 'page');
    return RecitationDraft._(
      studentId: studentId,
      firstPage: page,
      lastPage: page,
      marks: const {},
      editedRange: null,
      grade: null,
      note: '',
    );
  }

  final String studentId;
  final int firstPage;

  /// The page on screen: the last one turned to.
  final int lastPage;

  /// One mistake per word.
  final Map<WordRef, MistakeType> marks;

  /// The exact range the teacher set in the summary, or null for the range
  /// of the pages shown.
  final AyahRange? editedRange;

  /// Not chosen until the summary; a recitation is saved only with one.
  final RecitationGrade? grade;

  /// As typed; sent trimmed, and left out when blank.
  final String note;

  /// The pages shown, in order.
  List<int> get pages => [for (var p = firstPage; p <= lastPage; p++) p];

  /// Whether there is a page after the one on screen.
  bool get canTurnPage => lastPage < _lastMushafPage;

  /// Whether leaving now would lose something the teacher did: a mark, a
  /// turned page, a grade or a note.
  bool get hasProgress =>
      marks.isNotEmpty ||
      lastPage > firstPage ||
      grade != null ||
      note.isNotEmpty;

  bool get noteTooLong => note.length > recitationNoteMaxLength;

  bool get tooManyMistakes => marks.length > recitationMaxMistakes;

  /// Whether the summary may be saved: a grade, and a note and mistakes
  /// within the API's limits.
  bool get canSave => grade != null && !noteTooLong && !tooManyMistakes;

  /// The recited range: [editedRange], or from the first ayah of the first
  /// page to the last ayah of the page on screen.
  AyahRange range(MushafRepository mushaf) =>
      editedRange ?? mushaf.rangeOfPages(firstPage, lastPage);

  /// [word] marked with [type], replacing a mark it had. A word outside an
  /// edited range was recited after all, so the range goes back to the
  /// pages'.
  RecitationDraft marked(WordRef word, MistakeType type) {
    final range = editedRange;
    return _copy(
      marks: {...marks, word: type},
      editedRange: range != null && !range.contains(word.ayahRef)
          ? null
          : range,
    );
  }

  /// [word] without its mark.
  RecitationDraft unmarked(WordRef word) =>
      _copy(marks: {...marks}..remove(word));

  /// The next page on screen. The pages' range grows, so an edited range
  /// is dropped. Throws a [StateError] on the last page of the mushaf.
  RecitationDraft nextPage() {
    if (!canTurnPage) {
      throw StateError('Page $lastPage is the last page of the mushaf');
    }
    return _copy(lastPage: lastPage + 1, editedRange: null);
  }

  /// The draft with [range] as the recited range, and how many marks fell
  /// outside it and were removed (the API refuses a mistake outside the
  /// range).
  ({RecitationDraft draft, int dropped}) withRange(AyahRange range) {
    final kept = {
      for (final MapEntry(key: word, value: type) in marks.entries)
        if (range.contains(word.ayahRef)) word: type,
    };
    return (
      draft: _copy(marks: kept, editedRange: range),
      dropped: marks.length - kept.length,
    );
  }

  RecitationDraft withGrade(RecitationGrade grade) => _copy(grade: grade);

  RecitationDraft withNote(String note) => _copy(note: note);

  /// What is saved. Throws a [StateError] unless [canSave].
  RecitationRecord toRecord(MushafRepository mushaf) {
    final grade = this.grade;
    if (grade == null || !canSave) {
      throw StateError('The recitation cannot be saved yet');
    }
    final trimmed = note.trim();
    final mistakes = marks.entries.toList()
      ..sort((a, b) => _compareWords(a.key, b.key));
    return RecitationRecord(
      studentId: studentId,
      range: range(mushaf),
      grade: grade,
      note: trimmed.isEmpty ? null : trimmed,
      mistakes: [for (final m in mistakes) (word: m.key, type: m.value)],
    );
  }

  static int _compareWords(WordRef a, WordRef b) {
    final ayah = a.ayahRef.compareTo(b.ayahRef);
    return ayah != 0 ? ayah : a.wordIndex.compareTo(b.wordIndex);
  }

  static const int _lastMushafPage = 604;

  // A sentinel, so `_copy(editedRange: null)` can clear the range.
  static const Object _keep = Object();

  RecitationDraft _copy({
    int? lastPage,
    Map<WordRef, MistakeType>? marks,
    Object? editedRange = _keep,
    RecitationGrade? grade,
    String? note,
  }) => RecitationDraft._(
    studentId: studentId,
    firstPage: firstPage,
    lastPage: lastPage ?? this.lastPage,
    marks: marks ?? this.marks,
    editedRange: identical(editedRange, _keep)
        ? this.editedRange
        : editedRange as AyahRange?,
    grade: grade ?? this.grade,
    note: note ?? this.note,
  );
}
