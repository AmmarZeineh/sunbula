import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/di.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/sync/connectivity_watcher.dart';
import 'package:sunbula/core/sync/outbox_repository.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/class_session/domain/class_session_repository.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_page.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/surah.dart';

/// A mushaf that knows only the surah names the class screens print.
class FakeMushaf implements MushafRepository {
  @override
  int juzOf(AyahRef a) => throw UnimplementedError();

  @override
  AyahRef juzStart(int n) => throw UnimplementedError();

  @override
  Surah surah(int n) => switch (n) {
    78 => const Surah(78, 'النبأ', 40, 582),
    80 => const Surah(80, 'عبس', 42, 585),
    _ => Surah(n, 'سورة $n', 10, 1),
  };

  @override
  int pageOf(AyahRef a) => 582;

  @override
  Future<MushafPage> page(int number) => throw UnimplementedError();

  @override
  List<AyahRef> ayahsOnPage(int page) => throw UnimplementedError();

  @override
  AyahRange rangeOfPages(int from, int to) => throw UnimplementedError();
}

/// A repository whose sessions the test pushes, recording every save.
class FakeClassSessionRepository implements ClassSessionRepository {
  final StreamController<ClassSession?> controller =
      StreamController<ClassSession?>.broadcast();
  final List<Map<String, AttendanceStatus>> saves = [];

  /// For each save, the status each marked student had in the session it
  /// was given: the real repository queues only marks that differ from it.
  final List<Map<String, AttendanceStatus?>> seen = [];

  /// Thrown by the next [saveAttendance], [end] or [reopen], once.
  Object? failNext;

  /// Every [end] (true) and [reopen] (false), in order.
  final List<bool> endings = [];

  bool _hasLatest = false;
  ClassSession? _latest;

  /// Pushes [session] to the screen; a screen that starts later gets it first.
  void emit(ClassSession? session) {
    _hasLatest = true;
    _latest = session;
    controller.add(session);
  }

  @override
  Stream<ClassSession?> watchToday(String circleId) async* {
    if (_hasLatest) {
      yield _latest;
    }
    yield* controller.stream;
  }

  @override
  Future<void> saveAttendance(
    ClassSession session,
    Map<String, AttendanceStatus> marks,
  ) async {
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
    saves.add(Map.of(marks));
    seen.add({
      for (final id in marks.keys)
        id: session.students.where((s) => s.id == id).firstOrNull?.status,
    });
  }

  @override
  Future<void> end(ClassSession session) => _setEnded(true);

  @override
  Future<void> reopen(ClassSession session) => _setEnded(false);

  /// Like the real repository: the phone's session follows the write.
  Future<void> _setEnded(bool ended) async {
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      throw failure;
    }
    endings.add(ended);
    if (_latest case final latest?) {
      emit(latest.copyWith(ended: ended));
    }
  }
}

StudentRecitation recitation({
  int surah = 78,
  List<int> pages = const [582],
  RecitationGrade? grade = RecitationGrade.excellent,
}) => StudentRecitation(
  range: AyahRange(AyahRef(surah, 1), AyahRef(surah, 16)),
  pages: pages,
  grade: grade,
  recordedAt: DateTime.utc(2026, 11, 10, 7),
  unsent: false,
);

SessionStudent student(
  String id, {
  String? name,
  AttendanceStatus? status,
  bool recited = false,
  StudentRecitation? last,
}) => SessionStudent(
  id: id,
  fullName: name ?? 'طالب $id',
  status: status,
  lastRecitation: last ?? (recited ? recitation() : null),
  recitedToday: recited ? [recitation()] : const [],
);

ClassSession sessionOf(
  List<SessionStudent> students, {
  bool ended = false,
  LocalDate? date,
}) => ClassSession(
  circleId: 'circle-1',
  date: date ?? LocalDate(2026, 11, 10),
  students: students,
  ended: ended,
);

/// Nine students in the mockups' state: some present, one absent, one
/// unmarked, and (with [recited]) the first two having recited.
ClassSession mixedSession({bool recited = false, String? longName}) =>
    sessionOf([
      student(
        'a',
        name: longName ?? 'أحمد خالد',
        status: AttendanceStatus.present,
        recited: recited,
      ),
      student(
        'b',
        name: 'يوسف سامر',
        status: AttendanceStatus.present,
        recited: recited,
        last: recitation(surah: 80, pages: [585]),
      ),
      student(
        'c',
        name: 'مصطفى علي',
        status: AttendanceStatus.late,
        last: recitation(pages: [582, 583], grade: RecitationGrade.repeat),
      ),
      student('d', name: 'زيد محمد', status: AttendanceStatus.excused),
      student('e', name: 'علي حسن', status: AttendanceStatus.absent),
      student('f', name: 'سامي نور'),
    ]);

class _FakeOutbox implements OutboxRepository {
  @override
  Stream<int> watchUnsentCount() => const Stream<int>.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _OnlineWatcher implements ConnectivityWatcher {
  @override
  bool get isOnline => true;

  @override
  Stream<bool> get changes => const Stream<bool>.empty();
}

/// Registers in the service locator what the teacher's class screen looks up,
/// for tests that open the whole app. Resets the locator after the test.
///
/// With no [session], nothing is downloaded and the screen settles on its
/// empty state. The mushaf is [mushaf], or one that knows a few surah names.
void registerClassSessionFakes({
  ClassSession? session,
  MushafRepository? mushaf,
}) {
  sl
    ..registerSingleton<ClassSessionRepository>(
      FakeClassSessionRepository()..emit(session),
    )
    ..registerSingleton<OutboxRepository>(_FakeOutbox())
    ..registerSingleton<ConnectivityWatcher>(_OnlineWatcher())
    ..registerSingletonAsync<MushafRepository>(
      () async => mushaf ?? FakeMushaf(),
    );
  addTearDown(sl.reset);
}
