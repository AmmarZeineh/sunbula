import '../../../core/domain/local_date.dart';

/// What a record still on the phone is.
enum RecordKind { attendance, recitation }

/// A record the server refused for good. It is kept, never dropped, until
/// it is sent again ([UnsentRecords.retry]).
final class RefusedRecord {
  const RefusedRecord({
    required this.id,
    required this.kind,
    required this.code,
    this.studentName,
    this.date,
  });

  /// The queued item's id, for [UnsentRecords.retry].
  final String id;
  final RecordKind kind;

  /// The server's error code, such as `RECORDED_AT_IN_FUTURE`.
  final String code;

  /// A recitation's student, when the phone knows the name.
  final String? studentName;

  /// An attendance sheet's class day.
  final LocalDate? date;
}

/// The signed-in account's records still on the phone.
final class UnsentSummary {
  UnsentSummary({required this.count, required List<RefusedRecord> refused})
    : refused = List.unmodifiable(refused);

  static final UnsentSummary none = UnsentSummary(count: 0, refused: const []);

  /// Records not yet accepted (each attendance mark and each recitation
  /// counts once), the refused ones included.
  final int count;

  /// The refused ones, oldest first.
  final List<RefusedRecord> refused;

  bool get isEmpty => count == 0;
}

/// The records waiting on the phone, and sending them.
abstract interface class UnsentRecords {
  /// Now, then on every change.
  Stream<UnsentSummary> watch();

  /// Sends what waits, at once (refused records stay refused).
  Future<void> sendNow();

  /// Queues the refused record [id] again and sends it.
  Future<void> retry(String id);
}
