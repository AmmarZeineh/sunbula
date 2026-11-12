import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/recitation/domain/recitation_draft.dart';

void main() {
  late AssetMushafRepository mushaf;
  setUpAll(() async => mushaf = await AssetMushafRepository.load());

  RecitationDraft draft([int page = 582]) =>
      RecitationDraft.start('student-1', page);

  const a = WordRef(78, 2, 1);
  const b = WordRef(78, 20, 3);

  test('two marks on one word keeps the last', () {
    final d = draft()
        .marked(a, MistakeType.forgot)
        .marked(a, MistakeType.tajweed);
    expect(d.marks, {a: MistakeType.tajweed});
  });

  test('remove mark', () {
    final d = draft()
        .marked(a, MistakeType.forgot)
        .marked(b, MistakeType.hesitation)
        .unmarked(a);
    expect(d.marks, {b: MistakeType.hesitation});
    expect(d.unmarked(const WordRef(1, 1, 1)).marks, d.marks);
  });

  test('range computed from pages 582–583', () {
    final one = draft();
    expect(one.range(mushaf), AyahRange(AyahRef(78, 1), AyahRef(78, 30)));

    final two = one.nextPage();
    expect(two.pages, [582, 583]);
    expect(two.lastPage, 583);
    expect(two.range(mushaf), AyahRange(AyahRef(78, 1), AyahRef(79, 15)));
  });

  test('editing range drops out-of-range mistakes with notice', () {
    final marked = draft()
        .nextPage()
        .marked(a, MistakeType.forgot)
        .marked(b, MistakeType.diacritics)
        .marked(const WordRef(79, 3, 1), MistakeType.prompted);

    final edited = marked.withRange(AyahRange(AyahRef(78, 1), AyahRef(78, 16)));
    expect(edited.dropped, 2);
    expect(edited.draft.marks, {a: MistakeType.forgot});
    expect(
      edited.draft.range(mushaf),
      AyahRange(AyahRef(78, 1), AyahRef(78, 16)),
    );

    final none = edited.draft.withRange(
      AyahRange(AyahRef(78, 1), AyahRef(78, 40)),
    );
    expect(none.dropped, 0);
  });

  test(
    'marking a word outside the edited range brings back the pages range',
    () {
      final edited = draft()
          .withRange(AyahRange(AyahRef(78, 1), AyahRef(78, 16)))
          .draft;
      expect(
        edited.marked(a, MistakeType.forgot).editedRange,
        edited.editedRange,
        reason: 'a word inside keeps the range',
      );
      final outside = edited.marked(b, MistakeType.forgot);
      expect(outside.editedRange, isNull);
      expect(outside.range(mushaf), AyahRange(AyahRef(78, 1), AyahRef(78, 30)));
    },
  );

  test('turning the page drops an edited range', () {
    final edited = draft()
        .withRange(AyahRange(AyahRef(78, 5), AyahRef(78, 30)))
        .draft;
    expect(edited.nextPage().editedRange, isNull);
  });

  test('there is no page after 604', () {
    final last = draft(604);
    expect(last.canTurnPage, isFalse);
    expect(last.nextPage, throwsStateError);
    expect(draft(603).canTurnPage, isTrue);
    expect(() => draft(0), throwsRangeError);
    expect(() => draft(605), throwsRangeError);
  });

  test('REPEAT grade allowed', () {
    final d = draft().withGrade(RecitationGrade.repeat);
    expect(d.canSave, isTrue);
    expect(d.toRecord(mushaf).grade, RecitationGrade.repeat);
  });

  test('a recitation is saved only with a grade', () {
    expect(draft().canSave, isFalse);
    expect(() => draft().toRecord(mushaf), throwsStateError);
  });

  test('note over 1000 chars blocked', () {
    final graded = draft().withGrade(RecitationGrade.good);
    final full = graded.withNote('م' * recitationNoteMaxLength);
    expect(full.noteTooLong, isFalse);
    expect(full.canSave, isTrue);

    final over = graded.withNote('م' * (recitationNoteMaxLength + 1));
    expect(over.noteTooLong, isTrue);
    expect(over.canSave, isFalse);
    expect(() => over.toRecord(mushaf), throwsStateError);
  });

  test('more mistakes than the API takes are blocked', () {
    var d = draft(2).withGrade(RecitationGrade.good);
    for (var i = 1; i <= recitationMaxMistakes + 1; i++) {
      d = d.marked(WordRef(2, 1, i), MistakeType.forgot);
    }
    expect(d.tooManyMistakes, isTrue);
    expect(d.canSave, isFalse);
    expect(d.unmarked(const WordRef(2, 1, 1)).canSave, isTrue);
  });

  test('the record has a trimmed note and mistakes in mushaf order', () {
    final record = draft()
        .nextPage()
        .marked(const WordRef(79, 1, 2), MistakeType.tajweed)
        .marked(b, MistakeType.forgot)
        .marked(const WordRef(78, 20, 1), MistakeType.diacritics)
        .marked(a, MistakeType.prompted)
        .withGrade(RecitationGrade.veryGood)
        .withNote('  أحسن اليوم  \n')
        .toRecord(mushaf);

    expect(record.studentId, 'student-1');
    expect(record.note, 'أحسن اليوم');
    expect(record.range, AyahRange(AyahRef(78, 1), AyahRef(79, 15)));
    expect(
      [for (final m in record.mistakes) m.word],
      [a, const WordRef(78, 20, 1), b, const WordRef(79, 1, 2)],
    );
    expect(record.mistakes.first.type, MistakeType.prompted);

    final blank = draft()
        .withGrade(RecitationGrade.good)
        .withNote('   ')
        .toRecord(mushaf);
    expect(blank.note, isNull);
  });

  test('only a mark, a turned page, a grade or a note counts as progress', () {
    expect(draft().hasProgress, isFalse);
    expect(draft().marked(a, MistakeType.forgot).hasProgress, isTrue);
    expect(draft().nextPage().hasProgress, isTrue);
    expect(draft().withGrade(RecitationGrade.good).hasProgress, isTrue);
    expect(draft().withNote('x').hasProgress, isTrue);
    expect(
      draft().marked(a, MistakeType.forgot).unmarked(a).hasProgress,
      isFalse,
    );
  });
}
