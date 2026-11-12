import 'dart:async';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/db/app_database.dart';
import 'package:sunbula/core/db/offline_cache.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/network/api_failure.dart';
import 'package:sunbula/core/network/dio_factory.dart';
import 'package:sunbula/core/storage/token_store.dart';
import 'package:sunbula/core/sync/signed_in_account.dart';
import 'package:sunbula/core/sync/sync_triggers.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/auth/domain/profile.dart';
import 'package:sunbula/features/class_session/data/prefetch_service.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/memory_token_store.dart';

/// 22:30 UTC on 9 November: already 10 November in Damascus.
final DateTime prefetchNow = DateTime.utc(2026, 11, 9, 22, 30);
final LocalDate damascusToday = LocalDate(2026, 11, 10);

const Profile teacher = Profile(
  accountId: 'acc-1',
  phone: '+963944123456',
  fullName: 'أحمد',
  roles: [
    TeacherRole(
      circleId: 'circle-1',
      circleName: 'حلقة الفجر',
      mosqueId: 'mosque-1',
      mosqueName: 'مسجد النور',
    ),
    ManagerRole(mosqueId: 'mosque-1', mosqueName: 'مسجد النور'),
    TeacherRole(
      circleId: 'circle-2',
      circleName: 'حلقة العصر',
      mosqueId: 'mosque-1',
      mosqueName: 'مسجد النور',
    ),
  ],
);

/// A fake API for the routes the prefetch reads.
class FakeReadServer {
  final Map<String, List<String>> circles = {
    'circle-1': ['student-1', 'student-2'],
    'circle-2': ['student-3'],
  };

  bool offline = false;

  /// Paths answered 403 NOT_ALLOWED.
  final Set<String> refused = {};

  /// When set, the next students list waits for it.
  Completer<void>? holdStudents;

  final List<RequestOptions> requests = [];

  Future<FakeReply> handle(RequestOptions request) async {
    requests.add(request);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: request,
        reason: 'offline',
      );
    }
    if (refused.contains(request.path)) {
      return FakeReply.error(403, 'NOT_ALLOWED');
    }
    final path = request.path;
    final students = RegExp(r'^/api/v1/circles/([^/]+)/students$');
    final today = RegExp(r'^/api/v1/circles/([^/]+)/sessions/today$');
    final progress = RegExp(r'^/api/v1/students/([^/]+)/progress$');
    final recitations = RegExp(r'^/api/v1/students/([^/]+)/recitations$');
    if (students.firstMatch(path) case final m?) {
      final hold = holdStudents;
      if (hold != null) {
        holdStudents = null;
        await hold.future;
      }
      return FakeReply(200, [
        for (final id in circles[m.group(1)]!) studentJson(id, m.group(1)!),
      ]);
    }
    if (today.firstMatch(path) case final m?) {
      return FakeReply(200, {
        'date': '$damascusToday',
        'scheduled': true,
        'session': null,
        'students': [
          for (final id in circles[m.group(1)]!)
            {'id': id, 'fullName': 'طالب $id'},
        ],
      });
    }
    if (progress.hasMatch(path)) {
      return FakeReply(200, {
        'memorizedWords': 120,
        'totalWords': 77430,
        'percent': 0.15,
        'pages': ['FULL', 'PARTIAL'],
        'surahs': [
          {'surah': 1, 'status': 'FULL'},
        ],
        'sources': {'app': 100, 'paper': 20},
      });
    }
    if (recitations.firstMatch(path) case final m?) {
      final student = m.group(1)!;
      return FakeReply(200, {
        'items': [
          for (var i = 1; i <= 5; i++)
            {
              'id': '$student-rec-$i',
              'studentId': student,
              'circleId': 'circle-1',
              'mosqueId': 'mosque-1',
              'sessionId': null,
              'from': {'surah': 2, 'ayah': i},
              'to': {'surah': 2, 'ayah': i + 1},
              'grade': 'GOOD',
              'note': null,
              'mistakes': [
                {'surah': 2, 'ayah': i, 'word': 1, 'type': 'TAJWEED'},
              ],
              'pages': [i + 1],
              'recordedBy': 'acc-1',
              'recordedAt': '2026-11-0${i}T07:00:00.000Z',
              'updatedAt': '2026-11-0${i}T07:00:00.000Z',
            },
        ],
        'nextCursor': 'more',
      });
    }
    return FakeReply.error(404, 'ROUTE_NOT_FOUND');
  }
}

Map<String, Object?> studentJson(String id, String circleId) => {
  'id': id,
  'fullName': 'طالب $id',
  'gender': 'MALE',
  'status': 'ACTIVE',
  'currentCircleId': circleId,
  'currentMosqueId': 'mosque-1',
  'createdAt': '2026-09-01T00:00:00.000Z',
};

void main() {
  late AppDatabase db;
  late OfflineCache cache;
  late SignedInAccount account;
  late FakeReadServer server;
  late PrefetchService prefetch;
  late List<String> log;
  late Profile? profile;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cache = OfflineCache(db);
    account = SignedInAccount()..set('acc-1');
    server = FakeReadServer();
    log = [];
    profile = teacher;
    final api = createSunbulaApi(
      baseUrl: 'https://api.test',
      tokenStore: MemoryTokenStore(
        const AuthTokens(accessToken: 'access-1', refreshToken: 'refresh-1'),
      ),
      onSessionExpired: () {},
      httpClientAdapter: FakeHttpAdapter((request) {
        log.add('GET ${request.path}');
        return server.handle(request);
      }),
    );
    prefetch = PrefetchService(
      api: api,
      cache: cache,
      account: account,
      profile: () async => profile,
      clock: DamascusClock(now: () => prefetchNow),
      sendQueuedFirst: () async => log.add('drain'),
    );
  });
  tearDown(() => db.close());

  test('refresh caches each taught circle: its students, their progress, '
      'their last 5 recitations with mistakes, and today\'s sheet', () async {
    await prefetch.refresh();

    for (final (circle, students) in [
      ('circle-1', ['student-1', 'student-2']),
      ('circle-2', ['student-3']),
    ]) {
      final cached = await cache.watchStudents('acc-1', circle).first;
      expect([for (final s in cached!.value) s['id']], students);
      expect(cached.fetchedAt, prefetchNow);
      final sheet = await cache
          .watchSheet('acc-1', circle, damascusToday)
          .first;
      expect(sheet!.value['date'], '2026-11-10');
      expect(sheet.fetchedAt, prefetchNow);
    }
    for (final student in ['student-1', 'student-2', 'student-3']) {
      final progress = await cache.watchProgress('acc-1', student).first;
      expect(progress!.value['memorizedWords'], 120);
      expect(progress.fetchedAt, prefetchNow);
      final recitations = await cache.watchRecitations('acc-1', student).first;
      expect(recitations!.value, hasLength(5));
      expect(recitations.value.first['id'], '$student-rec-1');
      expect(recitations.value.first['mistakes'], [
        {'surah': 2, 'ayah': 1, 'word': 1, 'type': 'TAJWEED'},
      ]);
    }
    // Only the last five are asked for, and the manager role is left out.
    final recitationRequests = server.requests.where(
      (r) => r.path.endsWith('/recitations'),
    );
    expect(recitationRequests, hasLength(3));
    expect(
      recitationRequests.every((r) => r.queryParameters['limit'] == 5),
      isTrue,
    );
    expect(
      await cache.lastRecitationOfPage('acc-1', 'student-3', 4),
      containsPair('id', 'student-3-rec-3'),
    );
  });

  test('queued records are sent before anything is fetched', () async {
    await prefetch.refresh();

    expect(log.first, 'drain');
    expect(log.skip(1).every((entry) => entry.startsWith('GET ')), isTrue);
  });

  test('offline, refresh fails and keeps what was cached', () async {
    await prefetch.refresh();
    server.offline = true;

    await expectLater(prefetch.refresh(), throwsA(isA<NetworkFailure>()));

    final cached = await cache.watchStudents('acc-1', 'circle-1').first;
    expect(cached!.value, hasLength(2));
    expect(cached.fetchedAt, prefetchNow);
  });

  test('a student the server refuses is skipped; the rest is cached', () async {
    server.refused.add('/api/v1/students/student-2/progress');

    await prefetch.refresh();

    expect(await cache.watchProgress('acc-1', 'student-1').first, isNotNull);
    expect(await cache.watchProgress('acc-1', 'student-2').first, isNull);
    expect(await cache.watchRecitations('acc-1', 'student-2').first, isNotNull);
  });

  test('a circle no longer taught leaves the cache', () async {
    await prefetch.refresh();
    profile = Profile(
      accountId: 'acc-1',
      phone: teacher.phone,
      fullName: teacher.fullName,
      roles: [teacher.roles.first],
    );

    await prefetch.refresh();

    expect(await cache.watchStudents('acc-1', 'circle-2').first, isNull);
    expect(await cache.watchProgress('acc-1', 'student-3').first, isNull);
    expect(await cache.watchStudents('acc-1', 'circle-1').first, isNotNull);
  });

  test('a followed circle is fetched now and kept by every refresh until '
      'sign-out', () async {
    // Teaches circle-1 only; manages circle-2.
    profile = Profile(
      accountId: 'acc-1',
      phone: teacher.phone,
      fullName: teacher.fullName,
      roles: [teacher.roles.first],
    );

    expect(await prefetch.follow('circle-2'), isTrue);
    expect(await cache.watchStudents('acc-1', 'circle-2').first, isNotNull);

    await prefetch.refresh();
    expect(await cache.watchStudents('acc-1', 'circle-2').first, isNotNull);

    prefetch
      ..halt()
      ..resume();
    await prefetch.refresh();
    expect(await cache.watchStudents('acc-1', 'circle-2').first, isNull);
  });

  test('nothing is written once the account has changed', () async {
    final hold = Completer<void>();
    server.holdStudents = hold;

    final refreshing = prefetch.refresh();
    await Future<void>.delayed(Duration.zero);
    account.set(null);
    hold.complete();
    await refreshing;

    expect(await cache.watchStudents('acc-1', 'circle-1').first, isNull);
    expect(await cache.watchProgress('acc-1', 'student-1').first, isNull);
  });

  test('nothing is written once halted, even by a refresh in progress; '
      'resume lets the next refresh write', () async {
    final hold = Completer<void>();
    server.holdStudents = hold;

    final refreshing = prefetch.refresh();
    await Future<void>.delayed(Duration.zero);
    prefetch.halt();
    hold.complete();
    await refreshing;
    expect(await cache.watchStudents('acc-1', 'circle-1').first, isNull);

    // Halted: a new refresh writes nothing either.
    server.holdStudents = null;
    await prefetch.refresh();
    expect(await cache.watchStudents('acc-1', 'circle-1').first, isNull);

    prefetch.resume();
    await prefetch.refresh();
    expect(await cache.watchStudents('acc-1', 'circle-1').first, isNotNull);
  });

  test('nothing is fetched without a signed-in teacher', () async {
    account.set(null);
    await prefetch.refresh();
    account.set('acc-2');
    await prefetch.refresh();

    expect(server.requests, isEmpty);
  });

  test(
    'runs on sign-in, resume and reconnect, and keeps failures quiet',
    () async {
      final triggers = StreamController<SyncTrigger>();
      final subscription = prefetch.listen(triggers.stream);
      addTearDown(subscription.cancel);
      server.offline = true;

      for (final trigger in SyncTrigger.values) {
        triggers.add(trigger);
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }

      // Each one tried (queued records first) and failed without a sound.
      expect(log.where((entry) => entry == 'drain'), hasLength(3));
      server.offline = false;
      triggers.add(SyncTrigger.reconnected);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(await cache.watchStudents('acc-1', 'circle-1').first, isNotNull);
      await triggers.close();
    },
  );
}
