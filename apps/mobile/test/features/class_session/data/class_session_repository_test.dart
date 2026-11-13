import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/db/ended_sessions_store.dart';
import 'package:sunbula/core/db/offline_cache.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/sync/outbox_item.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/class_session/data/class_session_repository_impl.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/class_session/domain/student_gender.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_page.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/surah.dart';

import '../../../core/sync/sync_harness.dart';
import '../../../helpers/fake_http_adapter.dart';

/// Al-Baqarah 2:1–5 is page 2, 2:6 on is page 3.
class FakeMushaf implements MushafRepository {
  @override
  int juzOf(AyahRef a) => throw UnimplementedError();

  @override
  AyahRef juzStart(int n) => throw UnimplementedError();

  @override
  int pageOf(AyahRef a) => a.surah == 2 && a.ayah <= 5 ? 2 : 3;

  @override
  Future<MushafPage> page(int number) => throw UnimplementedError();

  @override
  List<AyahRef> ayahsOnPage(int page) => throw UnimplementedError();

  @override
  Surah surah(int n) => throw UnimplementedError();

  @override
  AyahRange rangeOfPages(int from, int to) => throw UnimplementedError();
}

final LocalDate classDay = LocalDate.parse(today);
final DateTime fetched = DateTime.utc(2026, 11, 10, 5);

Map<String, Object?> rosterStudent(String id, {String? gender}) => {
  'id': id,
  'fullName': 'طالب $id',
  'gender': ?gender,
  'status': 'ACTIVE',
  'currentCircleId': circleId,
  'currentMosqueId': 'mosque-1',
  'createdAt': '2026-09-01T00:00:00.000Z',
};

void main() {
  late SyncHarness h;
  late ClassSessionRepositoryImpl repository;
  var ids = 0;

  setUp(() {
    h = SyncHarness();
    ids = 0;
    repository = ClassSessionRepositoryImpl(
      cache: h.cache,
      outbox: h.outbox,
      ended: EndedSessionsStore(h.db),
      account: h.account,
      clock: DamascusClock(now: () => h.now),
      mushaf: Future.value(FakeMushaf()),
      newId: () => 'rec-${++ids}',
    );
  });
  tearDown(() => h.close());

  /// Caches the circle: students 1–3 in that order, with [statuses] on
  /// today's sheet and [recitations] per student.
  Future<void> cacheCircle({
    Map<String, String> statuses = const {},
    Map<String, List<Json>> recitations = const {},
  }) => h.cache.saveCircle(
    'acc-1',
    CircleSnapshot(
      circleId: circleId,
      date: classDay,
      students: [
        rosterStudent('student-1', gender: 'MALE'),
        rosterStudent('student-2', gender: 'FEMALE'),
        rosterStudent('student-3'),
      ],
      progress: const {},
      recitations: {
        for (final id in ['student-1', 'student-2', 'student-3'])
          id: recitations[id] ?? const [],
      },
      sheet: {
        'date': today,
        'scheduled': true,
        'session': null,
        'students': [
          for (final id in ['student-1', 'student-2', 'student-3'])
            {'id': id, 'fullName': 'طالب $id', 'status': statuses[id]},
        ],
      },
    ),
    fetchedAt: fetched,
  );

  /// The next session [watch] emits that [test] accepts.
  Future<ClassSession?> sessionWhere(
    Stream<ClassSession?> watch,
    bool Function(ClassSession? session) test,
  ) => watch.firstWhere(test).timeout(const Duration(seconds: 5));

  test('null while the circle was never fetched', () async {
    expect(await repository.watchToday(circleId).first, isNull);
  });

  test('null while nobody is signed in', () async {
    await cacheCircle();
    h.account.set(null);
    expect(await repository.watchToday(circleId).first, isNull);
  });

  test('the roster in its order, with the cached sheet\'s statuses', () async {
    await cacheCircle(statuses: {'student-1': 'PRESENT', 'student-3': 'LATE'});

    final session = (await repository.watchToday(circleId).first)!;

    expect(session.date, classDay);
    expect(session.fetchedAt, fetched);
    expect(
      [for (final s in session.students) s.id],
      ['student-1', 'student-2', 'student-3'],
    );
    expect(
      [for (final s in session.students) s.status],
      [AttendanceStatus.present, null, AttendanceStatus.late],
    );
    expect(session.students.first.gender, StudentGender.male);
    expect(session.students.last.gender, isNull);
    expect(session.students.any((s) => s.statusUnsent), isFalse);
  });

  test('saved attendance shows at once, offline, marked unsent', () async {
    await cacheCircle(statuses: {'student-1': 'PRESENT'});
    final watch = repository.watchToday(circleId).asBroadcastStream();
    final first = (await watch.first)!;

    await repository.saveAttendance(first, {
      'student-2': AttendanceStatus.absent,
      'student-3': AttendanceStatus.excused,
    });
    final after = (await sessionWhere(
      watch,
      (s) => s!.students[1].status != null,
    ))!;

    expect(
      [for (final s in after.students) s.status],
      [
        AttendanceStatus.present,
        AttendanceStatus.absent,
        AttendanceStatus.excused,
      ],
    );
    expect(
      [for (final s in after.students) s.statusUnsent],
      [false, true, true],
    );
    expect(after.hasUnsent, isTrue);
  });

  test('only changed marks are queued, each change with a new client record '
      'id', () async {
    await cacheCircle(statuses: {'student-1': 'PRESENT'});
    final watch = repository.watchToday(circleId).asBroadcastStream();
    final first = (await watch.first)!;

    // student-1 is already present: not queued.
    await repository.saveAttendance(first, {
      'student-1': AttendanceStatus.present,
      'student-2': AttendanceStatus.present,
    });
    final second = (await sessionWhere(
      watch,
      (s) => s!.students[1].status == AttendanceStatus.present,
    ))!;
    await repository.saveAttendance(second, {
      'student-2': AttendanceStatus.absent,
    });
    // Nothing changes: nothing is queued.
    await repository.saveAttendance(second, {
      'student-1': AttendanceStatus.present,
    });

    final items = await h.items();
    final records = [
      for (final item in items)
        for (final r in item.payload['records']! as List) r as Map,
    ];
    expect([for (final r in records) r['studentId']], ['student-2']);
    expect(records.single['status'], 'ABSENT');
    // The first record for student-2 was replaced in the queue by the
    // second, which carries an id of its own.
    expect(records.single['clientRecordId'], 'rec-2');
    expect(records.single['recordedAt'], syncNow.toIso8601String());
    expect(items.single.payload['date'], today);
  });

  test('a student not on the roster is not queued', () async {
    await cacheCircle();
    final session = (await repository.watchToday(circleId).first)!;

    await repository.saveAttendance(session, {
      'student-9': AttendanceStatus.present,
    });

    expect(await h.items(), isEmpty);
  });

  test('sent attendance stays as saved, no longer unsent', () async {
    await cacheCircle();
    final watch = repository.watchToday(circleId).asBroadcastStream();
    final first = (await watch.first)!;
    await repository.saveAttendance(first, {
      'student-1': AttendanceStatus.late,
    });

    await h.engine.drain();
    final sent = (await sessionWhere(
      watch,
      (s) => s!.students.first.status != null && !s.hasUnsent,
    ))!;

    expect(sent.students.first.status, AttendanceStatus.late);
    expect(h.sends, hasLength(1));
  });

  test('a queued recitation counts as recited today, with its pages; once '
      'sent it counts once', () async {
    await cacheCircle(statuses: {'student-1': 'PRESENT'});
    final watch = repository.watchToday(circleId).asBroadcastStream();
    await watch.first;

    await h.outbox.enqueue(
      OutboxKind.recitation,
      recitation('student-1', key: 'key-1')..['to'] = {'surah': 2, 'ayah': 8},
    );
    final queued = (await sessionWhere(watch, (s) => s!.canEnd))!;
    final mine = queued.students.first.recitedToday.single;
    expect(mine.unsent, isTrue);
    expect(mine.pages, [2, 3]);
    expect(mine.grade, RecitationGrade.good);
    expect(queued.next, isNull);

    // Every state on the way: the answer is cached a moment before the
    // item leaves the queue, and it must not count twice meanwhile.
    final seen = <int>[];
    final recording = watch.listen(
      (s) => seen.add(s!.students.first.recitedToday.length),
    );
    addTearDown(recording.cancel);
    await h.engine.drain();
    final sent = (await sessionWhere(watch, (s) => !s!.hasUnsent))!;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(seen, isNotEmpty);
    expect(seen, everyElement(1));
    expect(sent.students.first.recitedToday, hasLength(1));
    expect(sent.students.first.recitedToday.single.unsent, isFalse);
    expect(sent.summary().recitedCount, 1);
  });

  test('a recitation is today by the Damascus date', () async {
    await cacheCircle(
      statuses: {'student-1': 'PRESENT', 'student-2': 'PRESENT'},
      recitations: {
        // 01:30 on 10 November in Damascus.
        'student-1': [
          recitationReply(
            id: 'r-1',
            studentId: 'student-1',
            recordedAt: '2026-11-09T22:30:00.000Z',
          ),
        ],
        // 23:30 on 9 November in Damascus.
        'student-2': [
          recitationReply(
            id: 'r-2',
            studentId: 'student-2',
            recordedAt: '2026-11-09T20:30:00.000Z',
          ),
        ],
      },
    );

    final session = (await repository.watchToday(circleId).first)!;

    expect(session.students[0].hasRecitedToday, isTrue);
    expect(session.students[1].hasRecitedToday, isFalse);
    // Yesterday's still shows as "last time".
    expect(
      session.students[1].lastRecitation?.recordedAt,
      DateTime.utc(2026, 11, 9, 20, 30),
    );
    expect(session.next?.id, 'student-2');
  });

  test('another account\'s queue does not show', () async {
    await cacheCircle();
    await h.outbox.enqueue(
      OutboxKind.attendance,
      attendance([('r-1', 'student-1', 'PRESENT')]),
    );
    h.account.set('acc-2');
    await h.cache.saveCircle(
      'acc-2',
      CircleSnapshot(
        circleId: circleId,
        date: classDay,
        students: [rosterStudent('student-1')],
        progress: const {},
        recitations: const {},
        sheet: null,
      ),
      fetchedAt: fetched,
    );

    final session = (await repository.watchToday(circleId).first)!;

    expect(session.students.single.status, isNull);
  });

  test(
    'a queued attendance item for another day or circle does not show',
    () async {
      await cacheCircle();
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-1', 'student-1', 'PRESENT')], date: '2026-11-09'),
      );
      await h.outbox.enqueue(
        OutboxKind.attendance,
        attendance([('r-2', 'student-2', 'PRESENT')], circle: 'circle-2'),
      );

      final session = (await repository.watchToday(circleId).first)!;

      expect(session.students.every((s) => s.status == null), isTrue);
    },
  );

  test('a send that fails keeps the record shown and unsent', () async {
    await cacheCircle();
    h.server.script.add(FakeReply.error(503, 'UNAVAILABLE'));
    final watch = repository.watchToday(circleId).asBroadcastStream();
    final first = (await watch.first)!;
    await repository.saveAttendance(first, {
      'student-1': AttendanceStatus.present,
    });

    await h.engine.drain();
    final session = await sessionWhere(
      watch,
      (s) => s!.students.first.status != null,
    );

    expect(session!.students.first.status, AttendanceStatus.present);
    expect(session.students.first.statusUnsent, isTrue);
    expect(await h.items(), hasLength(1));
  });

  group('ending the class', () {
    test('ended shows at once and nothing is queued for it', () async {
      await cacheCircle(statuses: {'student-1': 'PRESENT'});
      final watch = repository.watchToday(circleId).asBroadcastStream();
      final open = (await sessionWhere(watch, (s) => s != null))!;
      expect(open.ended, isFalse);

      await repository.end(open);

      final ended = (await sessionWhere(watch, (s) => s!.ended))!;
      expect(ended.students.first.status, AttendanceStatus.present);
      expect(await h.outbox.unsentCount(), 0);
    });

    test('ended survives a new repository, as after a restart', () async {
      await cacheCircle();
      await repository.end((await repository.watchToday(circleId).first)!);

      final restarted = ClassSessionRepositoryImpl(
        cache: h.cache,
        outbox: h.outbox,
        ended: EndedSessionsStore(h.db),
        account: h.account,
        clock: DamascusClock(now: () => h.now),
        mushaf: Future.value(FakeMushaf()),
      );

      expect((await restarted.watchToday(circleId).first)!.ended, isTrue);
    });

    test('reopening opens it again', () async {
      await cacheCircle();
      final watch = repository.watchToday(circleId).asBroadcastStream();
      final open = (await sessionWhere(watch, (s) => s != null))!;
      await repository.end(open);
      final ended = (await sessionWhere(watch, (s) => s!.ended))!;

      await repository.reopen(ended);

      expect(await sessionWhere(watch, (s) => !s!.ended), isNotNull);
    });

    test('ended is for that day, circle and account only', () async {
      await cacheCircle();
      await repository.end((await repository.watchToday(circleId).first)!);

      expect((await repository.watchToday(circleId).first)!.ended, isTrue);

      h.account.set('acc-2');
      await h.cache.saveCircle(
        'acc-2',
        CircleSnapshot(
          circleId: circleId,
          date: classDay,
          students: [rosterStudent('student-1')],
          progress: const {},
          recitations: const {},
          sheet: null,
        ),
        fetchedAt: fetched,
      );
      expect((await repository.watchToday(circleId).first)!.ended, isFalse);

      h.account.set('acc-1');
      h.now = h.now.add(const Duration(days: 1));
      expect((await repository.watchToday(circleId).first)!.ended, isFalse);
    });
  });
}
