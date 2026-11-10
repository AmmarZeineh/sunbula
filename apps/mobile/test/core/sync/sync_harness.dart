import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:sunbula/core/db/app_database.dart';
import 'package:sunbula/core/db/offline_cache.dart';
import 'package:sunbula/core/network/dio_factory.dart';
import 'package:sunbula/core/network/session_alive.dart';
import 'package:sunbula/core/storage/token_store.dart';
import 'package:sunbula/core/sync/outbox_item.dart';
import 'package:sunbula/core/sync/outbox_repository.dart';
import 'package:sunbula/core/sync/outbox_sender.dart';
import 'package:sunbula/core/sync/signed_in_account.dart';
import 'package:sunbula/core/sync/sync_engine.dart';
import 'package:sunbula/core/sync/sync_triggers.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../../helpers/fake_connectivity.dart';
import '../../helpers/fake_http_adapter.dart';
import '../../helpers/memory_token_store.dart';

/// The harness's "now": Tuesday 10 November 2026, 10:00 in Damascus.
final DateTime syncNow = DateTime.utc(2026, 11, 10, 7);

const String today = '2026-11-10';
const String circleId = 'circle-1';

/// The attendance payload for [circle] on [date]: one record per
/// `(clientRecordId, studentId, status)`.
Map<String, Object?> attendance(
  List<(String, String, String)> records, {
  String circle = circleId,
  String date = today,
  DateTime? recordedAt,
}) => {
  'circleId': circle,
  'date': date,
  'records': [
    for (final (id, student, status) in records)
      {
        'clientRecordId': id,
        'studentId': student,
        'status': status,
        'recordedAt': (recordedAt ?? syncNow).toIso8601String(),
      },
  ],
};

/// A recitation payload for [student] under [key].
Map<String, Object?> recitation(String student, {required String key}) => {
  'studentId': student,
  'idempotencyKey': key,
  'recordedAt': syncNow.toIso8601String(),
  'sessionDate': today,
  'from': {'surah': 2, 'ayah': 1},
  'to': {'surah': 2, 'ayah': 5},
  'grade': 'GOOD',
  'mistakes': [
    {'surah': 2, 'ayah': 2, 'word': 3, 'type': 'FORGOT'},
  ],
};

/// A fake API for the outbox's two routes and the token refresh.
///
/// Only `Bearer <validAccess>` is accepted; anything else is 401
/// UNAUTHENTICATED, like an expired access token. `refresh-1` rotates to
/// `access-2`/`refresh-2` unless [refuseRefresh] is set.
class FakeSyncServer {
  String validAccess = 'access-1';
  bool refuseRefresh = false;

  /// Each request, as `METHOD path`, in order.
  final List<String> calls = [];

  /// The JSON body of each attendance or recitation request, in order.
  final List<Map<String, Object?>> bodies = [];

  /// Replies taken, in order, by the next attendance or recitation
  /// requests instead of the normal answer: a [FakeReply], or [offline] for
  /// a request that never reaches the server.
  final List<Object> script = [];

  static const Object offline = Object();

  /// Students whose new attendance records are rejected, with the code.
  final Map<String, String> rejectStudents = {};

  final Set<String> appliedRecordIds = {};

  /// Each student's status as the server holds it now.
  final Map<String, String> statusOf = {};

  /// The recitations created, by idempotency key.
  final Map<String, Map<String, Object?>> recitations = {};

  /// The outcome the server gave each attendance record it was sent, in
  /// order: `applied`, `unchanged` (a repeat) or `rejected`.
  final List<String> outcomes = [];

  /// The path of a secured route that only answers 200 (another screen's
  /// call, made with the session).
  static const String pingPath = '/api/v1/ping';

  Future<FakeReply> handle(RequestOptions request) async {
    calls.add('${request.method} ${request.path}');
    if (request.path == '/api/v1/auth/refresh') {
      final body = request.data as Map<String, Object?>;
      if (refuseRefresh || body['refreshToken'] != 'refresh-1') {
        return FakeReply.error(401, 'INVALID_REFRESH_TOKEN');
      }
      validAccess = 'access-2';
      return const FakeReply(200, {
        'accessToken': 'access-2',
        'refreshToken': 'refresh-2',
      });
    }
    if (authorizationOf(request) != 'Bearer $validAccess') {
      return FakeReply.error(401, 'UNAUTHENTICATED');
    }
    if (request.path == pingPath) {
      return const FakeReply(200, {'ok': true});
    }
    bodies.add((request.data as Map).cast<String, Object?>());
    if (script.isNotEmpty) {
      final next = script.removeAt(0);
      if (identical(next, offline)) {
        throw DioException.connectionError(
          requestOptions: request,
          reason: 'offline',
        );
      }
      return next as FakeReply;
    }
    final attendancePath = RegExp(
      r'^/api/v1/circles/([^/]+)/sessions/([^/]+)/attendance$',
    ).firstMatch(request.path);
    if (attendancePath != null && request.method == 'PUT') {
      return _sync(attendancePath.group(2)!, bodies.last);
    }
    final recitationPath = RegExp(
      r'^/api/v1/students/([^/]+)/recitations$',
    ).firstMatch(request.path);
    if (recitationPath != null && request.method == 'POST') {
      return _submit(recitationPath.group(1)!, bodies.last);
    }
    return FakeReply.error(404, 'ROUTE_NOT_FOUND');
  }

  FakeReply _sync(String date, Map<String, Object?> body) {
    final records = (body['records']! as List).cast<Map<Object?, Object?>>();
    final results = <Map<String, Object?>>[];
    for (final record in records) {
      final id = record['clientRecordId']! as String;
      final rejected = rejectStudents[record['studentId']];
      if (appliedRecordIds.contains(id)) {
        results.add({'clientRecordId': id, 'outcome': 'unchanged'});
      } else if (rejected != null) {
        results.add({
          'clientRecordId': id,
          'outcome': 'rejected',
          'code': rejected,
        });
      } else {
        appliedRecordIds.add(id);
        statusOf[record['studentId']! as String] = record['status']! as String;
        results.add({'clientRecordId': id, 'outcome': 'applied'});
      }
      outcomes.add(results.last['outcome']! as String);
    }
    return FakeReply(200, {
      'date': date,
      'scheduled': true,
      'session': null,
      'students': [
        for (final record in records)
          {
            'id': record['studentId'],
            'fullName': 'طالب ${record['studentId']}',
            'status': record['status'],
          },
      ],
      'results': results,
    });
  }

  FakeReply _submit(String studentId, Map<String, Object?> body) {
    final key = body['idempotencyKey']! as String;
    final existing = recitations[key];
    if (existing != null) {
      return FakeReply(200, existing);
    }
    final created = recitationReply(
      id: 'rec-${recitations.length + 1}',
      studentId: studentId,
      body: body,
    );
    recitations[key] = created;
    return FakeReply(201, created);
  }
}

/// The API's recitation for a submitted [body].
Map<String, Object?> recitationReply({
  required String id,
  required String studentId,
  Map<String, Object?>? body,
  List<int> pages = const [2],
  String recordedAt = '2026-11-10T07:00:00.000Z',
}) => {
  'id': id,
  'studentId': studentId,
  'circleId': circleId,
  'mosqueId': 'mosque-1',
  'sessionId': null,
  'from': body?['from'] ?? {'surah': 2, 'ayah': 1},
  'to': body?['to'] ?? {'surah': 2, 'ayah': 5},
  'grade': body?['grade'] ?? 'GOOD',
  'note': null,
  'mistakes':
      body?['mistakes'] ??
      [
        {'surah': 2, 'ayah': 2, 'word': 3, 'type': 'FORGOT'},
      ],
  'pages': pages,
  'recordedBy': 'acc-1',
  'recordedAt': recordedAt,
  'updatedAt': recordedAt,
};

/// Builds the harness's outbox (the real one, or one that fails on cue).
typedef OutboxFactory =
    OutboxRepository Function({
      required AppDatabase db,
      required SignedInAccount account,
      DateTime Function()? now,
      String Function()? newId,
    });

/// The outbox, the engine and the real API client (with its auth
/// interceptor) over an in-memory database and a fake server.
class SyncHarness {
  SyncHarness({
    AuthTokens? stored = const AuthTokens(
      accessToken: 'access-1',
      refreshToken: 'refresh-1',
    ),
    AppDatabase? db,
    OutboxFactory outboxOf = OutboxRepository.new,
    OfflineCache Function(AppDatabase db) cacheOf = OfflineCache.new,
  }) : db = db ?? AppDatabase(NativeDatabase.memory()),
       tokens = MemoryTokenStore(stored) {
    adapter = FakeHttpAdapter(server.handle);
    api = createSunbulaApi(
      baseUrl: 'https://api.test',
      tokenStore: tokens,
      onSessionExpired: () => sessionsExpired++,
      onAuthenticatedResponse: sessionAlive.notify,
      httpClientAdapter: adapter,
    );
    outbox = outboxOf(
      db: this.db,
      account: account,
      now: () => now,
      newId: () => 'item-${++_ids}',
    );
    cache = cacheOf(this.db);
    sender = ApiOutboxSender(api);
    engine = newEngine();
  }

  final AppDatabase db;
  final SignedInAccount account = SignedInAccount()..set('acc-1');
  final FakeConnectivity connectivity = FakeConnectivity();
  final FakeSyncServer server = FakeSyncServer();
  final MemoryTokenStore tokens;
  final SessionAlive sessionAlive = SessionAlive();
  final StreamController<void> resumed = StreamController<void>.broadcast();
  late final FakeHttpAdapter adapter;
  late final SunbulaApi api;
  late final OutboxRepository outbox;
  late final OfflineCache cache;
  late final ApiOutboxSender sender;
  late SyncEngine engine;
  DateTime now = syncNow;
  int sessionsExpired = 0;
  int _ids = 0;

  /// An engine on the harness's outbox, as after the app starts again.
  SyncEngine newEngine({Duration pollInterval = const Duration(seconds: 60)}) =>
      SyncEngine(
        outbox: outbox,
        sender: sender,
        cache: cache,
        account: account,
        connectivity: connectivity,
        sessionValid: () async => await tokens.read() != null,
        sessionAlive: sessionAlive.confirmed,
        now: () => now,
        pollInterval: pollInterval,
      );

  /// Starts [engine] on the harness's triggers.
  Future<void> start() => engine.start(
    syncTriggers(
      account: account,
      connectivity: connectivity,
      resumed: resumed.stream,
    ),
  );

  /// The outbox requests the server saw (no refreshes), as `METHOD path`.
  List<String> get sends =>
      server.calls.where((c) => !c.endsWith('/auth/refresh')).toList();

  /// Stores an item as given, unchecked: one from another version of the
  /// app, or one a bug wrote.
  Future<void> insertRaw({
    required String id,
    required OutboxKind kind,
    required Map<String, Object?> payload,
    OutboxState state = OutboxState.pending,
  }) => db
      .into(db.outboxItems)
      .insert(
        OutboxItemsCompanion.insert(
          id: id,
          accountId: account.id!,
          kind: kind,
          payloadJson: jsonEncode(payload),
          createdAt: now,
          state: state,
        ),
      );

  Future<List<OutboxItem>> items() async {
    final rows = await (db.select(
      db.outboxItems,
    )..orderBy([(t) => OrderingTerm.asc(t.createdAt)])).get();
    return [for (final row in rows) OutboxRepository.itemOf(row)];
  }

  Future<void> close() async {
    await engine.dispose();
    await sessionAlive.dispose();
    await resumed.close();
    await db.close();
  }
}

/// Waits until [condition] holds, failing after [timeout].
Future<void> eventually(
  FutureOr<bool> Function() condition, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final deadline = DateTime.now().add(timeout);
  while (!await condition()) {
    if (DateTime.now().isAfter(deadline)) {
      throw TimeoutException('condition not met', timeout);
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
