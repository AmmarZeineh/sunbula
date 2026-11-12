import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/db/offline_cache.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/network/dio_factory.dart';
import 'package:sunbula/core/storage/token_store.dart';
import 'package:sunbula/core/sync/outbox_item.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/class_session/domain/student_gender.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/student_record/data/student_record_repository_impl.dart';
import 'package:sunbula/features/student_record/domain/student_record.dart';
import 'package:sunbula/features/student_record/domain/student_record_repository.dart';

import '../../../core/sync/sync_harness.dart';
import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/memory_token_store.dart';

const String studentId = 'student-1';

Json studentJson({String view = 'current'}) => view == 'history'
    ? {
        'id': studentId,
        'fullName': 'عمر يوسف',
        'status': 'ACTIVE',
        'view': 'history',
      }
    : {
        'id': studentId,
        'fullName': 'عمر يوسف',
        'gender': 'MALE',
        'status': 'ACTIVE',
        'currentCircleId': circleId,
        'currentMosqueId': 'mosque-1',
        'createdAt': '2026-09-01T08:00:00.000Z',
        'view': 'current',
        'guardians': [
          {
            'accountId': 'g-1',
            'phone': '+963900000001',
            'name': 'يوسف',
            'addedAt': '2026-09-01T08:00:00.000Z',
          },
          {
            'accountId': 'g-2',
            'phone': '+963900000002',
            'name': null,
            'addedAt': '2026-09-01T08:00:00.000Z',
          },
        ],
      };

/// 51 pages memorized, 3 of them only in part.
Json progressJson() => {
  'memorizedWords': 4000,
  'totalWords': 77430,
  'percent': 5.2,
  'pages': [
    for (var p = 1; p <= 604; p++)
      p >= 551
          ? 'FULL'
          : p >= 548
          ? 'PARTIAL'
          : 'NONE',
  ],
  'surahs': [
    for (var s = 1; s <= 114; s++)
      {'surah': s, 'status': s >= 65 ? 'FULL' : 'NONE'},
  ],
  'sources': {'app': 1500, 'paper': 2500},
};

Json recitationJson(
  String id, {
  required String recordedAt,
  int surah = 78,
  int from = 1,
  int to = 40,
  List<int> pages = const [582, 583],
  String grade = 'VERY_GOOD',
  String? note,
  List<Json> mistakes = const [],
}) => {
  'id': id,
  'studentId': studentId,
  'circleId': circleId,
  'mosqueId': 'mosque-1',
  'sessionId': null,
  'from': {'surah': surah, 'ayah': from},
  'to': {'surah': surah, 'ayah': to},
  'grade': grade,
  'note': note,
  'mistakes': mistakes,
  'pages': pages,
  'recordedBy': 'teacher-1',
  'recordedAt': recordedAt,
  'updatedAt': recordedAt,
};

Json paperJson(
  String id,
  String kind,
  int number, {
  String status = 'ACTIVE',
}) => {
  'id': id,
  'studentId': studentId,
  'mosqueId': 'mosque-1',
  'kind': kind,
  'number': number,
  'status': status,
  'enteredBy': 'teacher-1',
  'enteredAt': '2026-09-01T08:00:00.000Z',
  'revokedAt': null,
  'revokedBy': null,
};

Json attendanceJson(String date, String status, {String kind = 'SCHEDULED'}) =>
    {
      'id': 'att-$date',
      'sessionId': 'ses-$date',
      'studentId': studentId,
      'mosqueId': 'mosque-1',
      'status': status,
      'recordedBy': 'teacher-1',
      'recordedAt': '${date}T07:00:00.000Z',
      'updatedAt': '${date}T07:00:00.000Z',
      'circleId': circleId,
      'date': date,
      'kind': kind,
    };

/// The server's student routes, each answer replaceable.
class FakeRecordServer {
  Object? student = studentJson();
  Object? progress = progressJson();
  Object? page = {
    'items': [
      recitationJson(
        'r-2',
        recordedAt: '2026-11-10T07:30:00.000Z',
        note: 'أحسن',
        mistakes: [
          {'surah': 78, 'ayah': 2, 'word': 1, 'type': 'FORGOT'},
        ],
      ),
      recitationJson(
        'r-1',
        recordedAt: '2026-11-07T07:30:00.000Z',
        surah: 58,
        from: 1,
        to: 6,
        pages: [542],
        grade: 'REPEAT',
      ),
    ],
    'nextCursor': 'cursor-2',
  };
  Object? paper = [
    paperJson('p-1', 'JUZ', 30),
    paperJson('p-2', 'SURAH', 67),
    paperJson('p-3', 'JUZ', 29, status: 'REVOKED'),
  ];
  Object? attendance = [
    attendanceJson('2026-11-10', 'PRESENT'),
    attendanceJson('2026-11-03', 'ABSENT'),
    attendanceJson('2026-11-05', 'LATE', kind: 'EXTRA'),
  ];
  Object? recitation = recitationJson(
    'r-2',
    recordedAt: '2026-11-10T07:30:00.000Z',
  );

  /// Answered instead of a route's reply: [offline] or a [FakeReply].
  final Map<String, Object> overrides = {};
  static const Object offline = Object();

  Future<FakeReply> handle(RequestOptions request) async {
    final path = request.uri.path;
    final posting = request.method == 'POST';
    final route = switch (path) {
      _ when posting && path.endsWith('/paper-history') => 'paperAdd',
      _ when posting && path.endsWith('/revoke') => 'paperRevoke',
      _ when path.endsWith('/progress') => 'progress',
      _ when path.endsWith('/recitations') => 'recitations',
      _ when path.endsWith('/paper-history') => 'paper',
      _ when path.endsWith('/attendance') => 'attendance',
      _ when path.startsWith('/api/v1/recitations/') => 'recitation',
      _ => 'student',
    };
    switch (overrides[route]) {
      case offline:
        throw const SocketException('offline');
      case final FakeReply reply:
        return reply;
    }
    return FakeReply(200, switch (route) {
      'progress' => progress,
      'recitations' => page,
      'paper' => paper,
      'attendance' => attendance,
      'recitation' => recitation,
      'paperAdd' => {
        'entries': [
          for (final (i, e)
              in ((request.data as Map)['entries'] as List).indexed)
            paperJson('new-$i', e['kind'] as String, e['number'] as int),
        ],
      },
      'paperRevoke' => paperJson('p-1', 'JUZ', 30, status: 'REVOKED'),
      _ => student,
    });
  }

  void allOffline() {
    for (final route in [
      'student',
      'progress',
      'recitations',
      'paper',
      'attendance',
      'recitation',
    ]) {
      overrides[route] = offline;
    }
  }
}

void main() {
  late AssetMushafRepository mushaf;
  late SyncHarness h;
  late FakeRecordServer server;
  late FakeHttpAdapter adapter;
  late StudentRecordRepositoryImpl repository;

  setUpAll(() async => mushaf = await AssetMushafRepository.load());

  setUp(() {
    h = SyncHarness();
    server = FakeRecordServer();
    adapter = FakeHttpAdapter(server.handle);
    repository = StudentRecordRepositoryImpl(
      api: createSunbulaApi(
        baseUrl: 'https://api.test',
        tokenStore: MemoryTokenStore(
          const AuthTokens(accessToken: 'a', refreshToken: 'r'),
        ),
        onSessionExpired: () {},
        httpClientAdapter: adapter,
      ),
      cache: h.cache,
      outbox: h.outbox,
      account: h.account,
      clock: DamascusClock(now: () => h.now),
      mushaf: Future.value(mushaf),
    );
  });
  tearDown(() => h.close());

  Future<CurrentStudentRecord> loadCurrent() async =>
      await repository.load(studentId) as CurrentStudentRecord;

  /// What the teacher's prefetch leaves: the roster and the student's
  /// progress at [fetchedAt], and their recitations at [recitationsAt].
  Future<void> cacheStudent({
    required DateTime fetchedAt,
    DateTime? recitationsAt,
  }) async {
    final student = Map.of(studentJson())
      ..remove('view')
      ..remove('guardians');
    await h.cache.saveCircle(
      'acc-1',
      CircleSnapshot(
        circleId: circleId,
        date: LocalDate.parse(today),
        students: [student],
        progress: {studentId: progressJson()},
        recitations: const {},
        sheet: null,
      ),
      fetchedAt: fetchedAt,
    );
    await h.cache.saveRecitations('acc-1', studentId, [
      recitationJson('r-9', recordedAt: '2026-11-09T07:30:00.000Z'),
    ], fetchedAt: recitationsAt ?? fetchedAt);
  }

  group('from the server', () {
    test('history view hides progress and guardians', () async {
      server.student = studentJson(view: 'history');

      final record = await repository.load(studentId);

      expect(record, isA<HistoryStudentRecord>());
      expect(record.fullName, 'عمر يوسف');
      expect(record.active, isTrue);
      expect(
        adapter.requests.map((r) => r.uri.path),
        ['/api/v1/students/$studentId'],
        reason: 'nothing more is asked for a mosque the student left',
      );
    });

    test('the full record', () async {
      final record = await loadCurrent();

      expect(record.fullName, 'عمر يوسف');
      expect(record.since, DateTime.utc(2026, 9, 1, 8));
      expect(record.gender, StudentGender.male);
      expect(record.cachedAt, isNull);
      expect(record.guardians.map((g) => (g.name, g.phone)), [
        ('يوسف', '+963900000001'),
        (null, '+963900000002'),
      ]);
      final progress = record.progress!;
      expect(progress.fullPages, 54);
      expect(progress.fullSurahs, 50);
      expect(progress.appWords, 1500);
      expect(progress.paperWords, 2500);
      expect(progress.pages[547], Coverage.partial);
    });

    test('progress shows paper-history portions labeled من الورق', () async {
      final record = await loadCurrent();

      expect(record.paper, const [
        PaperPortion(PaperKind.juz, 30),
        PaperPortion(PaperKind.surah, 67),
      ], reason: 'a revoked portion no longer counts');
    });

    test('the latest recitations, newest first, with their mistakes', () async {
      final record = await loadCurrent();

      expect(record.recitations.map((r) => r.id), ['r-2', 'r-1']);
      expect(record.moreRecitations, isTrue);
      final latest = record.recitations.first;
      expect(latest.range, AyahRange(AyahRef(78, 1), AyahRef(78, 40)));
      expect(latest.pages, [582, 583]);
      expect(latest.grade, RecitationGrade.veryGood);
      expect(latest.note, 'أحسن');
      expect(latest.unsent, isFalse);
      expect(latest.mistakes, [
        (word: const WordRef(78, 2, 1), type: MistakeType.forgot),
      ]);
      expect(record.recitations.last.grade, RecitationGrade.repeat);
    });

    test("this month's attendance, oldest first", () async {
      final record = await loadCurrent();

      final asked = adapter.requests.singleWhere(
        (r) => r.uri.path.endsWith('/attendance'),
      );
      expect(asked.uri.queryParameters['month'], '2026-11');
      expect(record.attendance!.map((d) => (d.date.toString(), d.status)), [
        ('2026-11-03', AttendanceStatus.absent),
        ('2026-11-05', AttendanceStatus.late),
        ('2026-11-10', AttendanceStatus.present),
      ]);
      expect(record.attendance![1].extra, isTrue);
    });

    test('a recitation still on the phone leads the list', () async {
      await h.outbox.enqueue(OutboxKind.recitation, {
        'studentId': studentId,
        'idempotencyKey': 'k-1',
        'recordedAt': '2026-11-10T08:00:00.000Z',
        'sessionDate': today,
        'from': {'surah': 79, 'ayah': 1},
        'to': {'surah': 79, 'ayah': 14},
        'grade': 'GOOD',
        'note': 'راجع',
        'mistakes': [
          {'surah': 79, 'ayah': 3, 'word': 1, 'type': 'TAJWEED'},
        ],
      });
      await h.outbox.enqueue(OutboxKind.recitation, {
        'studentId': 'student-2',
        'idempotencyKey': 'k-2',
        'recordedAt': '2026-11-10T08:05:00.000Z',
        'sessionDate': today,
        'from': {'surah': 78, 'ayah': 1},
        'to': {'surah': 78, 'ayah': 5},
        'grade': 'GOOD',
        'mistakes': <Object?>[],
      });

      final record = await loadCurrent();

      expect(record.recitations.map((r) => r.id), [null, 'r-2', 'r-1']);
      final unsent = record.recitations.first;
      expect(unsent.unsent, isTrue);
      expect(unsent.pages, [583], reason: 'from the mushaf, by its range');
      expect(unsent.note, 'راجع');
      expect(unsent.mistakes.single.type, MistakeType.tajweed);
    });

    test('a queued recitation the server already has shows once', () async {
      await h.outbox.enqueue(OutboxKind.recitation, {
        'studentId': studentId,
        'idempotencyKey': 'k-1',
        'recordedAt': '2026-11-10T07:30:00.000Z',
        'sessionDate': today,
        'from': {'surah': 78, 'ayah': 1},
        'to': {'surah': 78, 'ayah': 40},
        'grade': 'VERY_GOOD',
        'mistakes': <Object?>[],
      });

      final record = await loadCurrent();

      expect(record.recitations.map((r) => r.id), ['r-2', 'r-1']);
    });

    test('ids are escaped in the path', () async {
      await repository.load('a/b');

      expect(adapter.requests.first.uri.path, '/api/v1/students/a%2Fb');
    });

    test('a refusal is its code', () async {
      server.overrides['student'] = FakeReply.error(403, 'NOT_ALLOWED');
      await expectLater(
        repository.load(studentId),
        throwsA(const RecordRefused('NOT_ALLOWED')),
      );
    });

    test('a refused part refuses the record', () async {
      server.overrides['progress'] = FakeReply.error(403, 'NOT_ALLOWED');
      await expectLater(
        repository.load(studentId),
        throwsA(const RecordRefused('NOT_ALLOWED')),
      );
    });
  });

  group('offline', () {
    test('teacher offline sees cached record with last-updated time', () async {
      await cacheStudent(
        fetchedAt: DateTime.utc(2026, 11, 10, 5),
        recitationsAt: DateTime.utc(2026, 11, 9, 18),
      );
      server.allOffline();

      final record = await loadCurrent();

      expect(record.fullName, 'عمر يوسف');
      expect(record.gender, StudentGender.male);
      expect(
        record.cachedAt,
        DateTime.utc(2026, 11, 9, 18),
        reason: 'as old as its oldest part',
      );
      expect(record.progress!.fullPages, 54);
      expect(record.recitations.map((r) => r.id), ['r-9']);
      expect(record.attendance, isNull);
      expect(record.guardians, isEmpty);
      expect(record.moreRecitations, isFalse);
    });

    test('offline part way through reads the copy whole', () async {
      await cacheStudent(fetchedAt: DateTime.utc(2026, 11, 10, 5));
      server.overrides['attendance'] = FakeRecordServer.offline;

      final record = await loadCurrent();

      expect(record.cachedAt, DateTime.utc(2026, 11, 10, 5));
    });

    test('the copy shows the recitations still on the phone', () async {
      await cacheStudent(fetchedAt: DateTime.utc(2026, 11, 10, 5));
      await h.outbox.enqueue(OutboxKind.recitation, {
        'studentId': studentId,
        'idempotencyKey': 'k-1',
        'recordedAt': '2026-11-10T08:00:00.000Z',
        'sessionDate': today,
        'from': {'surah': 78, 'ayah': 1},
        'to': {'surah': 78, 'ayah': 16},
        'grade': 'GOOD',
        'mistakes': <Object?>[],
      });
      server.allOffline();

      final record = await loadCurrent();

      expect(record.recitations.map((r) => (r.id, r.unsent)), [
        (null, true),
        ('r-9', false),
      ]);
    });

    test('offline with no copy is RecordOffline', () async {
      server.allOffline();
      await expectLater(
        repository.load(studentId),
        throwsA(const RecordOffline()),
      );
    });

    test("another account's copy is not shown", () async {
      await cacheStudent(fetchedAt: DateTime.utc(2026, 11, 10, 5));
      h.account.set('acc-2');
      server.allOffline();
      await expectLater(
        repository.load(studentId),
        throwsA(const RecordOffline()),
      );
    });
  });

  group('one recitation', () {
    test('as a notification opens it', () async {
      final recitation = await repository.recitation(studentId, 'r-2');

      expect(recitation.id, 'r-2');
      expect(adapter.requests.single.uri.path, '/api/v1/recitations/r-2');
    });

    test("another student's recitation is not shown", () async {
      server.recitation = {
        ...recitationJson('r-2', recordedAt: '2026-11-10T07:30:00.000Z'),
        'studentId': 'student-2',
      };
      await expectLater(
        repository.recitation(studentId, 'r-2'),
        throwsA(const RecordRefused('RECITATION_NOT_FOUND')),
      );
    });

    test('offline, from the copy', () async {
      await cacheStudent(fetchedAt: DateTime.utc(2026, 11, 10, 5));
      server.allOffline();

      expect((await repository.recitation(studentId, 'r-9')).id, 'r-9');
      await expectLater(
        repository.recitation(studentId, 'r-404'),
        throwsA(const RecordOffline()),
      );
    });
  });

  group('more recitations', () {
    test('the next page starts at the cursor', () async {
      server.page = {
        'items': [
          recitationJson('r-0', recordedAt: '2026-11-01T07:30:00.000Z'),
        ],
        'nextCursor': null,
      };

      final page = await repository.recitations(studentId, after: 'cursor-2');

      expect(adapter.requests.single.uri.queryParameters['cursor'], 'cursor-2');
      expect(page.items.map((r) => r.id), ['r-0']);
      expect(page.next, isNull);
    });

    test('offline is RecordOffline', () async {
      server.allOffline();
      await expectLater(
        repository.recitations(studentId, after: 'cursor-2'),
        throwsA(const RecordOffline()),
      );
    });
  });

  test('attendance of another month', () async {
    final days = await repository.attendance(studentId, year: 2026, month: 3);

    expect(adapter.requests.single.uri.queryParameters['month'], '2026-03');
    expect(days, hasLength(3));
  });

  group('paper history', () {
    test('saved entries keep their ids', () async {
      final record = await loadCurrent();

      expect(record.paper.map((p) => p.entryId), ['p-1', 'p-2']);
    });

    test('adding posts each portion', () async {
      await repository.addPaper(studentId, const [
        PaperPortion(PaperKind.juz, 27),
        PaperPortion(PaperKind.surah, 36),
      ]);

      final sent = adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.uri.path, '/api/v1/students/student-1/paper-history');
      expect((sent.data as Map)['entries'], [
        {'kind': 'JUZ', 'number': 27},
        {'kind': 'SURAH', 'number': 36},
      ]);
    });

    test('many portions go in batches the API accepts', () async {
      await repository.addPaper(studentId, [
        for (var n = 1; n <= 70; n++) PaperPortion(PaperKind.surah, n),
      ]);

      expect(
        adapter.requests.map(
          (r) => ((r.data as Map)['entries'] as List).length,
        ),
        [30, 30, 10],
      );
    });

    test('removing revokes the entry', () async {
      await repository.removePaper('p/1');

      final sent = adapter.requests.single;
      expect(sent.method, 'POST');
      expect(sent.uri.path, '/api/v1/paper-history/p%2F1/revoke');
    });

    test('a refusal is its code', () async {
      server.overrides['paperAdd'] = FakeReply.error(403, 'STUDENT_NOT_ACTIVE');
      await expectLater(
        repository.addPaper(studentId, const [PaperPortion(PaperKind.juz, 1)]),
        throwsA(const RecordRefused('STUDENT_NOT_ACTIVE')),
      );
    });

    test('offline is RecordOffline', () async {
      server.overrides['paperRevoke'] = FakeRecordServer.offline;
      await expectLater(
        repository.removePaper('p-1'),
        throwsA(const RecordOffline()),
      );
    });
  });
}
