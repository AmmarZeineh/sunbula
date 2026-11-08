import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';

void main() {
  test('refs are values, usable as map keys', () {
    final marks = {
      const WordRef(78, 2, 1): const MistakeMark(MistakeType.forgot),
    };

    expect(marks[WordRef(78, 2, 1)], const MistakeMark(MistakeType.forgot));
    expect(const WordRef(78, 2, 1).ayahRef, const AyahRef(78, 2));
    expect(AyahRef(2, 1), const AyahRef(2, 1));
  });

  test('ayah refs order by surah, then ayah', () {
    final refs = [const AyahRef(2, 1), const AyahRef(1, 7), const AyahRef(2, 2)]
      ..sort();

    expect(refs, const [AyahRef(1, 7), AyahRef(2, 1), AyahRef(2, 2)]);
    expect(const AyahRef(1, 7) < const AyahRef(2, 1), isTrue);
  });

  test('a range is inclusive and must not run backwards', () {
    final range = AyahRange(const AyahRef(78, 1), const AyahRef(78, 40));

    expect(range.contains(const AyahRef(78, 40)), isTrue);
    expect(range.contains(const AyahRef(79, 1)), isFalse);
    expect(
      () => AyahRange(const AyahRef(78, 2), const AyahRef(78, 1)),
      throwsArgumentError,
    );
  });

  test('mistake types are the API codes', () {
    expect(
      [for (final t in MistakeType.values) t.code],
      [
        'FORGOT',
        'DIACRITICS',
        'PRONUNCIATION',
        'HESITATION',
        'TAJWEED',
        'PROMPTED',
      ],
    );
  });
}
