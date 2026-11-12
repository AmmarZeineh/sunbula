import '../../class_session/domain/recitation_grade.dart';
import '../../mushaf/domain/ayah_range.dart';
import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/word_ref.dart';

/// One mistake of a recitation.
typedef RecitationMistake = ({WordRef word, MistakeType type});

/// A finished recitation, as it is saved.
final class RecitationRecord {
  RecitationRecord({
    required this.studentId,
    required this.range,
    required this.grade,
    required this.note,
    required List<RecitationMistake> mistakes,
  }) : mistakes = List.unmodifiable(mistakes);

  final String studentId;
  final AyahRange range;
  final RecitationGrade grade;

  /// Trimmed, or null when there is none.
  final String? note;

  /// In mushaf order, at most one per word, all within [range].
  final List<RecitationMistake> mistakes;
}
