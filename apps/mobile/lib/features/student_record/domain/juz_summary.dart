import 'juz_progress.dart';
import 'student_record.dart';

/// What the thirty juz add up to, for the progress card's summary line.
final class JuzSummary {
  const JuzSummary({required this.full, required this.partial});

  /// Juz memorized completely.
  final int full;

  /// The juz memorized in part, in order (1 to 30).
  final List<int> partial;

  bool get isEmpty => full == 0 && partial.isEmpty;
}

/// The whole and the partly memorized juz among [juz].
JuzSummary juzSummary(List<JuzProgress> juz) => JuzSummary(
  full: juz.where((j) => j.coverage == Coverage.full).length,
  partial: [
    for (final j in juz)
      if (j.coverage == Coverage.partial) j.juz,
  ],
);
