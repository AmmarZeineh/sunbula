import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../../../core/db/offline_cache.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/sync/signed_in_account.dart';
import '../../../core/sync/sync_triggers.dart';
import '../../../core/time/damascus_clock.dart';
import '../../auth/domain/profile.dart';

/// Fetches what a teacher needs in class with no connection, whenever there
/// is one, into the [OfflineCache].
///
/// For each circle the signed-in account teaches: its students, each
/// student's progress and last [recitationsPerStudent] recitations (with
/// their mistakes, for the marks of a page recited before), and today's
/// sheet (Damascus).
class PrefetchService {
  PrefetchService({
    required SunbulaApi api,
    required this._cache,
    required this._account,
    required this._profile,
    required this._clock,
    this._sendQueuedFirst,
  }) : _students = api.getStudentsApi(),
       _progress = api.getProgressApi(),
       _recitations = api.getRecitationsApi(),
       _attendance = api.getAttendanceApi(),
       _api = api;

  /// How many of each student's latest recitations are kept.
  static const int recitationsPerStudent = OfflineCache.recitationsKept;

  /// Requests on the wire at once while fetching a circle's students.
  static const int _parallelRequests = 4;

  final StudentsApi _students;
  final ProgressApi _progress;
  final RecitationsApi _recitations;
  final AttendanceApi _attendance;
  final SunbulaApi _api;
  final OfflineCache _cache;
  final SignedInAccount _account;
  final Future<Profile?> Function() _profile;
  final DamascusClock _clock;
  final Future<void> Function()? _sendQueuedFirst;

  Future<void>? _refreshing;
  bool _refreshAgain = false;

  /// Bumped by [halt]: a refresh started under an older one writes nothing.
  int _generation = 0;

  /// Set between [halt] and [resume]: no refresh writes.
  bool _halted = false;

  /// Circles a manager opened ([follow]): fetched and kept like taught
  /// ones until sign-out.
  final Set<String> _followed = {};

  /// Fetches [circleId] (a circle the account manages) now, and with every
  /// refresh after, until sign-out, so its class can be recorded offline
  /// like a taught one. False when the server refuses the circle. Throws
  /// the [ApiFailure] that stopped it.
  Future<bool> follow(String circleId) async {
    final generation = _generation;
    final accountId = _account.id;
    if (accountId == null) {
      return false;
    }
    final snapshot = await _snapshotOf(circleId);
    if (snapshot == null || !_mayWrite(generation, accountId)) {
      return false;
    }
    _followed.add(circleId);
    await _cache.saveCircle(accountId, snapshot, fetchedAt: _clock.nowUtc());
    return true;
  }

  /// Stops every refresh from writing to the cache, the one in progress
  /// included, until [resume]: sign-out calls it before it ends the session,
  /// so nothing fetched for the account lands after its cache is cleared.
  void halt() {
    _generation++;
    _halted = true;
    _followed.clear();
  }

  /// Lets refreshes write again. A refresh in progress at [halt] still
  /// writes nothing.
  void resume() => _halted = false;

  /// Fetches every taught circle and saves each one as it arrives; what
  /// was cached before stays until replaced. A circle or a student the
  /// server refuses (no longer taught, moved away) is skipped.
  ///
  /// Queued records go first, so the fetched sheet includes them. A call
  /// during a refresh makes it fetch once more, and completes with it.
  /// Throws the [ApiFailure] that stopped it: no connection, a server
  /// error, or the session ended.
  Future<void> refresh() {
    final running = _refreshing;
    if (running != null) {
      _refreshAgain = true;
      return running;
    }
    return _refreshing = _refreshUntilQuiet().whenComplete(
      () => _refreshing = null,
    );
  }

  /// Refreshes on each of [triggers] (sign-in, resume, reconnect). Failures
  /// stay quiet: the cache keeps what it had, and shows when it was fetched.
  StreamSubscription<SyncTrigger> listen(Stream<SyncTrigger> triggers) =>
      triggers.listen((_) => refresh().ignore());

  Future<void> _refreshUntilQuiet() async {
    do {
      _refreshAgain = false;
      await _refreshOnce();
    } while (_refreshAgain);
  }

  Future<void> _refreshOnce() async {
    final generation = _generation;
    await _sendQueuedFirst?.call();
    final accountId = _account.id;
    final profile = await _profile();
    if (accountId == null || profile?.accountId != accountId) {
      return;
    }
    final circleIds = {
      for (final role in profile!.roles)
        if (role is TeacherRole) role.circleId,
      ..._followed,
    };
    // Sheets older than today (by the phone, or by the server when its day
    // is earlier) are no longer needed.
    var keepFrom = _clock.today();
    var everyCircle = true;
    for (final circleId in circleIds) {
      final snapshot = await _snapshotOf(circleId);
      // Signing out, signed out, or another account signed in, while it was
      // fetched: it is not this account's to keep.
      if (!_mayWrite(generation, accountId)) {
        return;
      }
      if (snapshot == null) {
        everyCircle = false;
        continue;
      }
      if (snapshot.date.compareTo(keepFrom) < 0) {
        keepFrom = snapshot.date;
      }
      // Checked just above, with no wait since: the save is queued before
      // anything a sign-out clears after halting.
      await _cache.saveCircle(accountId, snapshot, fetchedAt: _clock.nowUtc());
    }
    if (everyCircle && _mayWrite(generation, accountId)) {
      await _cache.prune(accountId, circleIds: circleIds, today: keepFrom);
    }
  }

  /// Whether a refresh started in [generation] for [accountId] may still
  /// write: not halted since, and the account still signed in.
  bool _mayWrite(int generation, String accountId) =>
      !_halted && _generation == generation && _account.id == accountId;

  /// The circle's data, or null when the server refuses the circle. Its
  /// sheet is filed under the server's today (Damascus), which a phone with
  /// a wrong date would not know.
  Future<CircleSnapshot?> _snapshotOf(String circleId) async {
    final students = await _orSkipped(
      () => _students.studentsControllerListInCircle(circleId: circleId),
    );
    final sheet = await _orSkipped(
      () => _attendance.attendanceControllerToday(id: circleId),
    );
    if (students == null) {
      return null;
    }
    final progress = <String, Json>{};
    final recitations = <String, List<Json>>{};
    final queue = [for (final s in students) s.id];
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final studentId = queue.removeAt(0);
        final studentProgress = await _orSkipped(
          () => _progress.progressControllerGet(id: studentId),
        );
        if (studentProgress != null) {
          progress[studentId] = _json(
            _api.serializers.serializeWith(
              StudentProgressDto.serializer,
              studentProgress,
            ),
          );
        }
        final page = await _orSkipped(
          () => _recitations.recitationsControllerList(
            id: studentId,
            limit: recitationsPerStudent,
          ),
        );
        if (page != null) {
          recitations[studentId] = [
            for (final recitation in page.items)
              _json(
                _api.serializers.serializeWith(
                  RecitationDto.serializer,
                  recitation,
                ),
              ),
          ];
        }
      }
    }

    await Future.wait([for (var i = 0; i < _parallelRequests; i++) worker()]);
    return CircleSnapshot(
      circleId: circleId,
      date: sheet == null ? _clock.today() : LocalDate.parse(sheet.date),
      students: [
        for (final student in students)
          _json(_api.serializers.serializeWith(StudentDto.serializer, student)),
      ],
      progress: progress,
      recitations: recitations,
      sheet: sheet == null
          ? null
          : _json(
              _api.serializers.serializeWith(
                TodaySessionResponseDto.serializer,
                sheet,
              ),
            ),
    );
  }

  /// The body [request] answers, or null when the server refuses it for
  /// good (403, 404, 409: that piece is skipped). Throws the [ApiFailure]
  /// of anything else.
  static Future<T?> _orSkipped<T>(
    Future<Response<T>> Function() request,
  ) async {
    try {
      return (await request()).data;
    } on DioException catch (e) {
      final failure = ApiFailure.fromDioException(e);
      if (failure is ServerFailure &&
          failure.isPermanent &&
          failure.status != 401) {
        return null;
      }
      throw failure;
    }
  }

  static Json _json(Object? json) => (json! as Map).cast<String, Object?>();
}
