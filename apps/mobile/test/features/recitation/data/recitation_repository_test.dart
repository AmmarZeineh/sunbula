import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/sync/outbox_item.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/recitation/data/recitation_repository_impl.dart';
import 'package:sunbula/features/recitation/domain/recitation_record.dart';

import '../../../core/sync/sync_harness.dart';

void main() {
  late AssetMushafRepository mushaf;
  late SyncHarness h;
  late RecitationRepositoryImpl repository;
  var keys = 0;

  setUpAll(() async => mushaf = await AssetMushafRepository.load());

  setUp(() {
    h = SyncHarness();
    keys = 0;
    repository = RecitationRepositoryImpl(
      cache: h.cache,
      outbox: h.outbox,
      account: h.account,
      clock: DamascusClock(now: () => h.now),
      mushaf: Future.value(mushaf),
      newId: () => '00000000-0000-4000-8000-00000000000${++keys}',
    );
  });
  tearDown(() => h.close());

  RecitationRecord record({
    String studentId = 'student-1',
    String? note,
    List<RecitationMistake> mistakes = const [
      (word: WordRef(78, 2, 1), type: MistakeType.forgot),
    ],
  }) => RecitationRecord(
    studentId: studentId,
    range: AyahRange(AyahRef(78, 1), AyahRef(78, 30)),
    grade: RecitationGrade.veryGood,
    note: note,
    mistakes: mistakes,
  );

  Future<List<OutboxItem>> queued() => h.outbox.watchQueued().first;

  group('save', () {
    test('save enqueues one item with idempotencyKey', () async {
      await repository.save(record(note: 'أحسن'));

      final items = await queued();
      expect(items, hasLength(1));
      expect(items.single.kind, OutboxKind.recitation);
      expect(items.single.payload, {
        'studentId': 'student-1',
        'idempotencyKey': '00000000-0000-4000-8000-000000000001',
        'recordedAt': h.now.toUtc().toIso8601String(),
        'sessionDate': today,
        'from': {'surah': 78, 'ayah': 1},
        'to': {'surah': 78, 'ayah': 30},
        'grade': 'VERY_GOOD',
        'note': 'أحسن',
        'mistakes': [
          {'surah': 78, 'ayah': 2, 'word': 1, 'type': 'FORGOT'},
        ],
      });
    });

    test('each save is a new recitation with its own key', () async {
      await repository.save(record());
      await repository.save(record());

      final items = await queued();
      expect(
        items.map((i) => i.payload['idempotencyKey']).toSet(),
        hasLength(2),
      );
    });

    test('a recitation without a note sends none', () async {
      await repository.save(record(mistakes: const []));

      final payload = (await queued()).single.payload;
      expect(payload.containsKey('note'), isFalse);
      expect(payload['mistakes'], isEmpty);
    });

    test('the server takes the queued recitation as it is', () async {
      await repository.save(record(note: 'أحسن'));
      await h.engine.drain();

      expect(h.sends, ['POST /api/v1/students/student-1/recitations']);
      final body = h.server.bodies.single;
      expect(body.containsKey('studentId'), isFalse);
      expect(body['idempotencyKey'], '00000000-0000-4000-8000-000000000001');
      expect(body['sessionDate'], today);
      expect(await queued(), isEmpty);
    });
  });

  group('previous mistakes', () {
    Map<String, Object?> recitation(
      String id, {
      required List<int> pages,
      required String recordedAt,
      required List<Map<String, Object?>> mistakes,
      Map<String, int> from = const {'surah': 78, 'ayah': 1},
      Map<String, int> to = const {'surah': 78, 'ayah': 30},
    }) => {
      ...recitationReply(
        id: id,
        studentId: 'student-1',
        pages: pages,
        recordedAt: recordedAt,
      ),
      'from': from,
      'to': to,
      'mistakes': mistakes,
    };

    test('previous mistakes for same page shown when cached', () async {
      await h.cache.saveRecitations('acc-1', 'student-1', [
        recitation(
          'r-2',
          pages: [583],
          recordedAt: '2026-11-09T07:00:00.000Z',
          from: const {'surah': 78, 'ayah': 31},
          to: const {'surah': 79, 'ayah': 15},
          mistakes: [
            {'surah': 78, 'ayah': 31, 'word': 1, 'type': 'FORGOT'},
          ],
        ),
        recitation(
          'r-1',
          pages: [582, 583],
          recordedAt: '2026-11-08T07:00:00.000Z',
          to: const {'surah': 79, 'ayah': 15},
          mistakes: [
            {'surah': 78, 'ayah': 6, 'word': 2, 'type': 'DIACRITICS'},
            {'surah': 79, 'ayah': 1, 'word': 1, 'type': 'TAJWEED'},
            {'surah': 78, 'ayah': 9, 'word': 1, 'type': 'NEW_KIND'},
          ],
        ),
      ], fetchedAt: h.now);

      // Page 582's newest is r-1; only its mistakes on page 582, and only
      // the types the app knows.
      expect(await repository.previousMistakes('student-1', 582), {
        const WordRef(78, 6, 2): MistakeType.diacritics,
      });
      expect(await repository.previousMistakes('student-1', 583), {
        const WordRef(78, 31, 1): MistakeType.forgot,
      });
      expect(await repository.previousMistakes('student-1', 584), isEmpty);
      expect(await repository.previousMistakes('student-2', 582), isEmpty);
    });

    test('a newer queued recitation of the page wins over the cache', () async {
      await h.cache.saveRecitations('acc-1', 'student-1', [
        recitation(
          'r-1',
          pages: [582],
          recordedAt: '2026-11-08T07:00:00.000Z',
          mistakes: [
            {'surah': 78, 'ayah': 6, 'word': 2, 'type': 'DIACRITICS'},
          ],
        ),
      ], fetchedAt: h.now);
      await repository.save(
        record(
          mistakes: const [
            (word: WordRef(78, 12, 3), type: MistakeType.hesitation),
          ],
        ),
      );
      await repository.save(
        record(
          studentId: 'student-2',
          mistakes: const [(word: WordRef(78, 1, 1), type: MistakeType.forgot)],
        ),
      );

      expect(await repository.previousMistakes('student-1', 582), {
        const WordRef(78, 12, 3): MistakeType.hesitation,
      });
      expect(await repository.previousMistakes('student-1', 583), isEmpty);
    });

    test('a queued recitation counts with nothing cached', () async {
      await repository.save(record());
      expect(await repository.previousMistakes('student-1', 582), {
        const WordRef(78, 2, 1): MistakeType.forgot,
      });
    });

    test('no one signed in reads nothing', () async {
      await repository.save(record());
      h.account.set(null);
      expect(await repository.previousMistakes('student-1', 582), isEmpty);
    });
  });
}
