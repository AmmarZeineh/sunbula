import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/db/app_database.dart';
import 'package:sunbula/core/db/offline_cache.dart';
import 'package:sunbula/core/domain/local_date.dart';

final DateTime fetched = DateTime.utc(2026, 11, 10, 5, 15);
final LocalDate today = LocalDate(2026, 11, 10);

Map<String, Object?> student(String id) => {
  'id': id,
  'fullName': 'طالب $id',
  'status': 'ACTIVE',
  'currentCircleId': 'circle-1',
  'currentMosqueId': 'mosque-1',
  'createdAt': '2026-09-01T00:00:00.000Z',
};

Map<String, Object?> recitationOn(String id, List<int> pages) => {
  'id': id,
  'pages': pages,
  'mistakes': [
    {'surah': 2, 'ayah': 2, 'word': 3, 'type': 'FORGOT'},
  ],
};

CircleSnapshot snapshot({
  String circleId = 'circle-1',
  List<String> students = const ['student-1', 'student-2'],
  LocalDate? date,
}) => CircleSnapshot(
  circleId: circleId,
  date: date ?? today,
  students: [for (final id in students) student(id)],
  progress: {
    for (final id in students) id: {'memorizedWords': 10, 'studentId': id},
  },
  recitations: {
    for (final id in students)
      id: [
        recitationOn('$id-rec-1', const [3]),
      ],
  },
  sheet: {'date': '${date ?? today}', 'scheduled': true, 'students': []},
);

void main() {
  late AppDatabase db;
  late OfflineCache cache;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cache = OfflineCache(db);
  });
  tearDown(() => db.close());

  test(
    'keeps what it saves for each account, with when it was fetched',
    () async {
      await cache.saveCircle('acc-1', snapshot(), fetchedAt: fetched);

      final students = await cache.watchStudents('acc-1', 'circle-1').first;
      expect(
        [for (final s in students!.value) s['id']],
        ['student-1', 'student-2'],
      );
      expect(students.fetchedAt, fetched);
      final progress = await cache.watchProgress('acc-1', 'student-1').first;
      expect(progress!.value['memorizedWords'], 10);
      final recitations = await cache
          .watchRecitations('acc-1', 'student-2')
          .first;
      expect(recitations!.value.single['id'], 'student-2-rec-1');
      final sheet = await cache.watchSheet('acc-1', 'circle-1', today).first;
      expect(sheet!.value['scheduled'], isTrue);
      expect(sheet.fetchedAt, fetched);

      // Another account on the phone sees none of it.
      expect(await cache.watchStudents('acc-2', 'circle-1').first, isNull);
      expect(await cache.watchProgress('acc-2', 'student-1').first, isNull);
      expect(await cache.watchSheet('acc-2', 'circle-1', today).first, isNull);
    },
  );

  test('a circle saved again replaces its students', () async {
    await cache.saveCircle('acc-1', snapshot(), fetchedAt: fetched);
    final later = fetched.add(const Duration(hours: 1));

    await cache.saveCircle(
      'acc-1',
      snapshot(students: ['student-3']),
      fetchedAt: later,
    );

    final students = await cache.watchStudents('acc-1', 'circle-1').first;
    expect([for (final s in students!.value) s['id']], ['student-3']);
    expect(students.fetchedAt, later);
  });

  test('the last recitation of a page comes with its mistakes', () async {
    await cache.saveRecitations('acc-1', 'student-1', [
      recitationOn('newest', [5, 6]),
      recitationOn('older', [3, 4]),
      recitationOn('oldest', [4]),
    ], fetchedAt: fetched);

    final last = await cache.lastRecitationOfPage('acc-1', 'student-1', 4);
    expect(last!['id'], 'older');
    expect((last['mistakes']! as List).single, {
      'surah': 2,
      'ayah': 2,
      'word': 3,
      'type': 'FORGOT',
    });
    expect(await cache.lastRecitationOfPage('acc-1', 'student-1', 7), isNull);
    expect(await cache.lastRecitationOfPage('acc-2', 'student-1', 4), isNull);
  });

  test('a recitation added later goes first and the oldest beyond five '
      'goes', () async {
    await cache.saveRecitations('acc-1', 'student-1', [
      for (var i = 1; i <= 5; i++) recitationOn('rec-$i', [i]),
    ], fetchedAt: fetched);

    await cache.addRecitation('acc-1', 'student-1', recitationOn('new', [9]));
    // Unknown student: there is no list to join.
    await cache.addRecitation('acc-1', 'student-9', recitationOn('x', [9]));

    final cached = await cache.watchRecitations('acc-1', 'student-1').first;
    expect(
      [for (final r in cached!.value) r['id']],
      ['new', 'rec-1', 'rec-2', 'rec-3', 'rec-4'],
    );
    expect(cached.fetchedAt, fetched);
    expect(await cache.watchRecitations('acc-1', 'student-9').first, isNull);
  });

  test('prune drops circles no longer taught, their students\' records and '
      'past sheets', () async {
    await cache.saveCircle(
      'acc-1',
      snapshot(date: LocalDate(2026, 11, 9)),
      fetchedAt: fetched,
    );
    await cache.saveCircle('acc-1', snapshot(), fetchedAt: fetched);
    await cache.saveCircle(
      'acc-1',
      snapshot(circleId: 'circle-2', students: ['student-7']),
      fetchedAt: fetched,
    );

    await cache.prune('acc-1', circleIds: {'circle-1'}, today: today);

    expect(await cache.watchStudents('acc-1', 'circle-1').first, isNotNull);
    expect(await cache.watchStudents('acc-1', 'circle-2').first, isNull);
    expect(await cache.watchProgress('acc-1', 'student-7').first, isNull);
    expect(await cache.watchRecitations('acc-1', 'student-7').first, isNull);
    expect(await cache.watchProgress('acc-1', 'student-1').first, isNotNull);
    expect(
      await cache.watchSheet('acc-1', 'circle-1', LocalDate(2026, 11, 9)).first,
      isNull,
    );
    expect(await cache.watchSheet('acc-1', 'circle-1', today).first, isNotNull);
  });

  test('clearAccount removes only that account\'s data', () async {
    await cache.saveCircle('acc-1', snapshot(), fetchedAt: fetched);
    await cache.saveCircle('acc-2', snapshot(), fetchedAt: fetched);

    await cache.clearAccount('acc-1');

    expect(await cache.watchStudents('acc-1', 'circle-1').first, isNull);
    expect(await cache.watchProgress('acc-1', 'student-1').first, isNull);
    expect(await cache.watchRecitations('acc-1', 'student-1').first, isNull);
    expect(await cache.watchSheet('acc-1', 'circle-1', today).first, isNull);
    expect(await cache.watchStudents('acc-2', 'circle-1').first, isNotNull);
    expect(await cache.watchSheet('acc-2', 'circle-1', today).first, isNotNull);
  });

  test('clearAllBut keeps only the signed-in account\'s data', () async {
    for (final accountId in ['acc-1', 'acc-2', 'acc-3']) {
      await cache.saveCircle(accountId, snapshot(), fetchedAt: fetched);
    }

    await cache.clearAllBut('acc-2');

    for (final accountId in ['acc-1', 'acc-3']) {
      expect(await cache.watchStudents(accountId, 'circle-1').first, isNull);
      expect(await cache.watchProgress(accountId, 'student-1').first, isNull);
      expect(
        await cache.watchRecitations(accountId, 'student-1').first,
        isNull,
      );
      expect(
        await cache.watchSheet(accountId, 'circle-1', today).first,
        isNull,
      );
    }
    expect(await cache.watchStudents('acc-2', 'circle-1').first, isNotNull);
    expect(await cache.watchSheet('acc-2', 'circle-1', today).first, isNotNull);
  });

  test('clearAllBut with nobody signed in clears every account', () async {
    await cache.saveCircle('acc-1', snapshot(), fetchedAt: fetched);
    await cache.saveCircle('acc-2', snapshot(), fetchedAt: fetched);

    await cache.clearAllBut(null);

    expect(await cache.watchStudents('acc-1', 'circle-1').first, isNull);
    expect(await cache.watchStudents('acc-2', 'circle-1').first, isNull);
    expect(await cache.watchProgress('acc-2', 'student-2').first, isNull);
  });

  test('finds a student in whichever circle has them, newest first', () async {
    await cache.saveCircle(
      'acc-1',
      snapshot(circleId: 'circle-1', students: const ['student-1']),
      fetchedAt: fetched,
    );
    final later = fetched.add(const Duration(hours: 1));
    await cache.saveCircle(
      'acc-1',
      snapshot(circleId: 'circle-2', students: const ['student-1']),
      fetchedAt: later,
    );

    final found = await cache.studentOf('acc-1', 'student-1');
    expect(found!.value['fullName'], 'طالب student-1');
    expect(found.fetchedAt, later, reason: 'moved: the newest fetch wins');
    expect(await cache.studentOf('acc-1', 'student-9'), isNull);
    expect(await cache.studentOf('acc-2', 'student-1'), isNull);
  });
}
