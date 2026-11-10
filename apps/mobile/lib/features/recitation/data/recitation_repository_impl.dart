import 'package:uuid/uuid.dart';

import '../../../core/db/offline_cache.dart';
import '../../../core/sync/outbox_item.dart';
import '../../../core/sync/outbox_repository.dart';
import '../../../core/sync/signed_in_account.dart';
import '../../../core/time/damascus_clock.dart';
import '../../mushaf/domain/ayah_ref.dart';
import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../mushaf/domain/word_ref.dart';
import '../domain/recitation_record.dart';
import '../domain/recitation_repository.dart';

typedef _Json = Map<String, Object?>;

/// Queues recitations in the outbox, and reads earlier mistakes from what
/// the phone holds: the cached recitations, with the queued ones laid over
/// them (a recitation saved offline counts as soon as it is saved).
class RecitationRepositoryImpl implements RecitationRepository {
  RecitationRepositoryImpl({
    required this._cache,
    required this._outbox,
    required this._account,
    required this._clock,
    required this._mushaf,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v4;

  final OfflineCache _cache;
  final OutboxRepository _outbox;
  final SignedInAccount _account;
  final DamascusClock _clock;
  final Future<MushafRepository> _mushaf;
  final String Function() _newId;

  @override
  Future<void> save(RecitationRecord record) {
    Map<String, int> ayah(AyahRef a) => {'surah': a.surah, 'ayah': a.ayah};
    final note = record.note;
    return _outbox.enqueue(OutboxKind.recitation, {
      'studentId': record.studentId,
      // New for every recitation and kept across retries: the server
      // answers a repeat as the first.
      'idempotencyKey': _newId(),
      'recordedAt': _clock.nowUtc().toIso8601String(),
      // Today's class of the student's circle, opened if missing.
      'sessionDate': _clock.today().toString(),
      'from': ayah(record.range.from),
      'to': ayah(record.range.to),
      'grade': record.grade.wireName,
      'note': ?note,
      'mistakes': [
        for (final m in record.mistakes)
          {
            'surah': m.word.surah,
            'ayah': m.word.ayah,
            'word': m.word.wordIndex,
            'type': m.type.code,
          },
      ],
    });
  }

  @override
  Future<Map<WordRef, MistakeType>> previousMistakes(
    String studentId,
    int page,
  ) async {
    final accountId = _account.id;
    if (accountId == null) {
      return const {};
    }
    final mushaf = await _mushaf;
    final onPage = mushaf.ayahsOnPage(page).toSet();
    bool covers(_Json r) => switch (_ayah(r['from'])) {
      final from? => switch (_ayah(r['to'])) {
        final to? => !(to < onPage.first || onPage.last < from),
        null => false,
      },
      null => false,
    };

    final candidates = <_Json>[
      ?await _cache.lastRecitationOfPage(accountId, studentId, page),
      for (final item in await _outbox.watchQueued().first)
        if (item.kind == OutboxKind.recitation &&
            item.payload['studentId'] == studentId &&
            covers(item.payload))
          item.payload,
    ];
    _Json? newest;
    DateTime? newestAt;
    for (final r in candidates) {
      final at = DateTime.tryParse(r['recordedAt'] as String? ?? '');
      if (at != null && (newestAt == null || at.isAfter(newestAt))) {
        newest = r;
        newestAt = at;
      }
    }
    return {
      for (final m in newest?['mistakes'] as List? ?? const [])
        if (_mistake(m) case (
          final word,
          final type,
        ) when onPage.contains(word.ayahRef))
          word: type,
    };
  }

  static AyahRef? _ayah(Object? json) => switch (json) {
    {'surah': final int surah, 'ayah': final int ayah} => AyahRef(surah, ayah),
    _ => null,
  };

  /// A mistake as the API and the queue write it, or null when it cannot be
  /// read.
  static (WordRef, MistakeType)? _mistake(Object? json) => switch (json) {
    {
      'surah': final int surah,
      'ayah': final int ayah,
      'word': final int word,
      'type': final Object? code,
    } =>
      switch (MistakeType.fromCode(code)) {
        final type? => (WordRef(surah, ayah, word), type),
        null => null,
      },
    _ => null,
  };
}
