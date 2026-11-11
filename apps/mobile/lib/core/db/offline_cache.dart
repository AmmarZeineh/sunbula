import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/local_date.dart';
import 'app_database.dart';
import 'tables/cached_progress.dart';
import 'tables/cached_recitations.dart';
import 'tables/cached_sessions.dart';
import 'tables/cached_students.dart';

part 'offline_cache.g.dart';

/// A JSON object, in the API's own shapes.
typedef Json = Map<String, Object?>;

/// A cached [value] and when it was fetched from the server (UTC), for the
/// "آخر تحديث" line.
final class Cached<T> {
  const Cached(this.value, this.fetchedAt);

  final T value;
  final DateTime fetchedAt;
}

/// What the server said about one circle, fetched together.
final class CircleSnapshot {
  const CircleSnapshot({
    required this.circleId,
    required this.date,
    required this.students,
    required this.progress,
    required this.recitations,
    required this.sheet,
  });

  final String circleId;

  /// The Damascus date of [sheet].
  final LocalDate date;

  /// The circle's students (`StudentDto`), in the server's order.
  final List<Json> students;

  /// Each student's progress (`StudentProgressDto`), by student id.
  final Map<String, Json> progress;

  /// Each student's latest recitations (`RecitationDto`, newest first,
  /// with their mistakes), by student id.
  final Map<String, List<Json>> recitations;

  /// The attendance sheet for [date] (`TodaySessionResponseDto`), if
  /// fetched.
  final Json? sheet;
}

/// The data a teacher needs in class with no connection: the circles'
/// students, their progress and latest recitations, and the day's sheet.
///
/// Read-through: screens read it, the prefetch fills it, and the sync
/// engine adds what the server answers. Every row is keyed by the account
/// it was fetched for, so nothing of one account shows to another.
@DriftAccessor(
  tables: [CachedStudents, CachedProgress, CachedRecitations, CachedSessions],
)
class OfflineCache extends DatabaseAccessor<AppDatabase>
    with _$OfflineCacheMixin {
  OfflineCache(super.attachedDatabase);

  /// How many recitations are kept per student.
  static const int recitationsKept = 5;

  /// Saves [snapshot] as one write: its students replace the circle's.
  Future<void> saveCircle(
    String accountId,
    CircleSnapshot snapshot, {
    required DateTime fetchedAt,
  }) => transaction(() async {
    await into(cachedStudents).insertOnConflictUpdate(
      CachedStudentsCompanion.insert(
        accountId: accountId,
        circleId: snapshot.circleId,
        studentsJson: jsonEncode(snapshot.students),
        fetchedAt: fetchedAt,
      ),
    );
    for (final MapEntry(key: studentId, value: progress)
        in snapshot.progress.entries) {
      await into(cachedProgress).insertOnConflictUpdate(
        CachedProgressCompanion.insert(
          accountId: accountId,
          studentId: studentId,
          progressJson: jsonEncode(progress),
          fetchedAt: fetchedAt,
        ),
      );
    }
    for (final MapEntry(key: studentId, value: recitations)
        in snapshot.recitations.entries) {
      await saveRecitations(
        accountId,
        studentId,
        recitations,
        fetchedAt: fetchedAt,
      );
    }
    if (snapshot.sheet case final sheet?) {
      await saveSheet(
        accountId,
        snapshot.circleId,
        snapshot.date,
        sheet,
        fetchedAt: fetchedAt,
      );
    }
  });

  /// Saves the attendance [sheet] of [circleId] on [date].
  Future<void> saveSheet(
    String accountId,
    String circleId,
    LocalDate date,
    Json sheet, {
    required DateTime fetchedAt,
  }) => into(cachedSessions).insertOnConflictUpdate(
    CachedSessionsCompanion.insert(
      accountId: accountId,
      circleId: circleId,
      date: date.toString(),
      sheetJson: jsonEncode(sheet),
      fetchedAt: fetchedAt,
    ),
  );

  /// Saves [studentId]'s latest [recitations], newest first.
  Future<void> saveRecitations(
    String accountId,
    String studentId,
    List<Json> recitations, {
    required DateTime fetchedAt,
  }) => into(cachedRecitations).insertOnConflictUpdate(
    CachedRecitationsCompanion.insert(
      accountId: accountId,
      studentId: studentId,
      recitationsJson: jsonEncode(
        recitations.take(recitationsKept).toList(growable: false),
      ),
      fetchedAt: fetchedAt,
    ),
  );

  /// Puts [recitation] (just accepted by the server) first among
  /// [studentId]'s cached ones. The list keeps when it was last fetched;
  /// a student with no cached list is left alone.
  Future<void> addRecitation(
    String accountId,
    String studentId,
    Json recitation,
  ) => transaction(() async {
    final row = await _recitationsRow(accountId, studentId).getSingleOrNull();
    if (row == null) {
      return;
    }
    final older = [
      for (final r in _list(row.recitationsJson))
        if (r['id'] != recitation['id']) r,
    ];
    await saveRecitations(accountId, studentId, [
      recitation,
      ...older,
    ], fetchedAt: row.fetchedAt);
  });

  /// Keeps only what [accountId] still needs: the circles in [circleIds],
  /// their students' records, and sheets from [today] on.
  Future<void> prune(
    String accountId, {
    required Set<String> circleIds,
    required LocalDate today,
  }) => transaction(() async {
    await (delete(cachedStudents)..where(
          (t) => t.accountId.equals(accountId) & t.circleId.isNotIn(circleIds),
        ))
        .go();
    await (delete(cachedSessions)..where(
          (t) =>
              t.accountId.equals(accountId) &
              (t.circleId.isNotIn(circleIds) |
                  t.date.isSmallerThanValue(today.toString())),
        ))
        .go();
    final students = <String>{};
    final circles = await (select(
      cachedStudents,
    )..where((t) => t.accountId.equals(accountId))).get();
    for (final circle in circles) {
      for (final student in _list(circle.studentsJson)) {
        if (student['id'] case final String id) {
          students.add(id);
        }
      }
    }
    await (delete(cachedProgress)..where(
          (t) => t.accountId.equals(accountId) & t.studentId.isNotIn(students),
        ))
        .go();
    await (delete(cachedRecitations)..where(
          (t) => t.accountId.equals(accountId) & t.studentId.isNotIn(students),
        ))
        .go();
  });

  /// Removes everything cached for any account but [keep] (the signed-in
  /// account, or null for none): at launch, what a sign-out whose clear
  /// failed left behind.
  Future<void> clearAllBut(String? keep) => transaction(() async {
    Expression<bool> others(GeneratedColumn<String> accountId) =>
        keep == null ? const Constant(true) : accountId.equals(keep).not();
    await (delete(cachedStudents)..where((t) => others(t.accountId))).go();
    await (delete(cachedProgress)..where((t) => others(t.accountId))).go();
    await (delete(cachedRecitations)..where((t) => others(t.accountId))).go();
    await (delete(cachedSessions)..where((t) => others(t.accountId))).go();
  });

  /// Removes everything cached for [accountId] (at sign-out).
  Future<void> clearAccount(String accountId) => transaction(() async {
    await (delete(
      cachedStudents,
    )..where((t) => t.accountId.equals(accountId))).go();
    await (delete(
      cachedProgress,
    )..where((t) => t.accountId.equals(accountId))).go();
    await (delete(
      cachedRecitations,
    )..where((t) => t.accountId.equals(accountId))).go();
    await (delete(
      cachedSessions,
    )..where((t) => t.accountId.equals(accountId))).go();
  });

  /// [circleId]'s students, or null when never fetched.
  Stream<Cached<List<Json>>?> watchStudents(
    String accountId,
    String circleId,
  ) =>
      (select(cachedStudents)..where(
            (t) => t.accountId.equals(accountId) & t.circleId.equals(circleId),
          ))
          .watchSingleOrNull()
          .map(
            (row) => row == null
                ? null
                : Cached(_list(row.studentsJson), row.fetchedAt),
          );

  /// [studentId] (a `StudentDto`) from whichever cached circle has them, or
  /// null when no cached circle does. With the student in more than one
  /// (moved between two fetches), the newest fetch wins.
  Future<Cached<Json>?> studentOf(String accountId, String studentId) async {
    final rows =
        await (select(cachedStudents)
              ..where((t) => t.accountId.equals(accountId))
              ..orderBy([(t) => OrderingTerm.desc(t.fetchedAt)]))
            .get();
    for (final row in rows) {
      for (final student in _list(row.studentsJson)) {
        if (student['id'] == studentId) {
          return Cached(student, row.fetchedAt);
        }
      }
    }
    return null;
  }

  /// [studentId]'s progress, or null when never fetched.
  Stream<Cached<Json>?> watchProgress(String accountId, String studentId) =>
      (select(cachedProgress)..where(
            (t) =>
                t.accountId.equals(accountId) & t.studentId.equals(studentId),
          ))
          .watchSingleOrNull()
          .map(
            (row) => row == null
                ? null
                : Cached(_object(row.progressJson), row.fetchedAt),
          );

  /// [studentId]'s latest recitations, newest first, each with its
  /// mistakes, or null when never fetched.
  Stream<Cached<List<Json>>?> watchRecitations(
    String accountId,
    String studentId,
  ) => _recitationsRow(accountId, studentId).watchSingleOrNull().map(
    (row) =>
        row == null ? null : Cached(_list(row.recitationsJson), row.fetchedAt),
  );

  /// [circleId]'s attendance sheet on [date], or null when never fetched.
  Stream<Cached<Json>?> watchSheet(
    String accountId,
    String circleId,
    LocalDate date,
  ) =>
      (select(cachedSessions)..where(
            (t) =>
                t.accountId.equals(accountId) &
                t.circleId.equals(circleId) &
                t.date.equals(date.toString()),
          ))
          .watchSingleOrNull()
          .map(
            (row) => row == null
                ? null
                : Cached(_object(row.sheetJson), row.fetchedAt),
          );

  /// Fires at once, then after every write to the cache.
  Stream<void> watchWrites() async* {
    yield null;
    yield* attachedDatabase.tableUpdates(
      TableUpdateQuery.onAllTables([
        cachedStudents,
        cachedProgress,
        cachedRecitations,
        cachedSessions,
      ]),
    );
  }

  /// The latest cached recitations of each of [studentIds] that has any,
  /// newest first.
  Future<Map<String, List<Json>>> recitationsOf(
    String accountId,
    Iterable<String> studentIds,
  ) async {
    final rows =
        await (select(cachedRecitations)..where(
              (t) =>
                  t.accountId.equals(accountId) & t.studentId.isIn(studentIds),
            ))
            .get();
    return {for (final row in rows) row.studentId: _list(row.recitationsJson)};
  }

  /// The newest cached recitation of [studentId] that covers mushaf [page],
  /// with its mistakes, or null.
  Future<Json?> lastRecitationOfPage(
    String accountId,
    String studentId,
    int page,
  ) async {
    final row = await _recitationsRow(accountId, studentId).getSingleOrNull();
    if (row == null) {
      return null;
    }
    for (final recitation in _list(row.recitationsJson)) {
      if (recitation['pages'] case final List<Object?> pages
          when pages.contains(page)) {
        return recitation;
      }
    }
    return null;
  }

  SimpleSelectStatement<$CachedRecitationsTable, CachedRecitationsRow>
  _recitationsRow(String accountId, String studentId) =>
      select(cachedRecitations)..where(
        (t) => t.accountId.equals(accountId) & t.studentId.equals(studentId),
      );

  static Json _object(String json) =>
      (jsonDecode(json) as Map).cast<String, Object?>();

  static List<Json> _list(String json) => [
    for (final item in jsonDecode(json) as List)
      (item as Map).cast<String, Object?>(),
  ];
}
