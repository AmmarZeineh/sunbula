import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/word_ref.dart';
import 'recitation_record.dart';

/// Saves recitations and reads what a student got wrong before. Works
/// offline: a saved recitation is queued on the phone and sent when there
/// is a connection.
abstract interface class RecitationRepository {
  /// Queues [record] as a new recitation of today's class, recorded now.
  /// Each call is a new recitation, never a retry of an earlier one.
  Future<void> save(RecitationRecord record);

  /// The mistakes on mushaf [page] of [studentId]'s newest recitation that
  /// covers it, whether it was sent or is still queued; empty when the
  /// phone holds none.
  Future<Map<WordRef, MistakeType>> previousMistakes(
    String studentId,
    int page,
  );
}
