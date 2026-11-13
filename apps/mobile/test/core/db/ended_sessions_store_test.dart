import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/db/app_database.dart';
import 'package:sunbula/core/db/ended_sessions_store.dart';
import 'package:sunbula/core/domain/local_date.dart';

final LocalDate today = LocalDate(2026, 11, 13);
final LocalDate yesterday = LocalDate(2026, 11, 12);
final DateTime at = DateTime.utc(2026, 11, 13, 6);

void main() {
  late AppDatabase db;
  late EndedSessionsStore store;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    store = EndedSessionsStore(db);
  });
  tearDown(() => db.close());

  test('a class is ended for its account, circle and date only', () async {
    await store.end('acc-1', 'circle-1', today, endedAt: at);

    expect(await store.isEnded('acc-1', 'circle-1', today), isTrue);
    expect(await store.isEnded('acc-2', 'circle-1', today), isFalse);
    expect(await store.isEnded('acc-1', 'circle-2', today), isFalse);
    expect(
      await store.isEnded('acc-1', 'circle-1', LocalDate(2026, 11, 14)),
      isFalse,
    );
  });

  test('reopening opens it again; ending twice is one row', () async {
    await store.end('acc-1', 'circle-1', today, endedAt: at);
    await store.end('acc-1', 'circle-1', today, endedAt: at);
    expect(await db.select(db.endedSessions).get(), hasLength(1));

    await store.reopen('acc-1', 'circle-1', today);

    expect(await store.isEnded('acc-1', 'circle-1', today), isFalse);
  });

  test('ending forgets the account\'s earlier days, nobody else\'s', () async {
    await store.end('acc-1', 'circle-1', yesterday, endedAt: at);
    await store.end('acc-2', 'circle-1', yesterday, endedAt: at);

    await store.end('acc-1', 'circle-2', today, endedAt: at);

    expect(await store.isEnded('acc-1', 'circle-1', yesterday), isFalse);
    expect(await store.isEnded('acc-2', 'circle-1', yesterday), isTrue);
    expect(await store.isEnded('acc-1', 'circle-2', today), isTrue);
  });

  test('every change is announced', () async {
    final writes = <void>[];
    final subscription = store.watchWrites().listen(writes.add);
    addTearDown(subscription.cancel);

    await store.end('acc-1', 'circle-1', today, endedAt: at);
    await pumpEventQueue();
    await store.reopen('acc-1', 'circle-1', today);
    await pumpEventQueue();

    expect(writes, hasLength(2));
  });

  test('clearAccount removes only that account\'s', () async {
    await store.end('acc-1', 'circle-1', today, endedAt: at);
    await store.end('acc-2', 'circle-1', today, endedAt: at);

    await store.clearAccount('acc-1');

    expect(await store.isEnded('acc-1', 'circle-1', today), isFalse);
    expect(await store.isEnded('acc-2', 'circle-1', today), isTrue);
  });

  test('clearAllBut keeps only the signed-in account\'s', () async {
    await store.end('acc-1', 'circle-1', today, endedAt: at);
    await store.end('acc-2', 'circle-1', today, endedAt: at);

    await store.clearAllBut('acc-1');
    expect(await store.isEnded('acc-1', 'circle-1', today), isTrue);
    expect(await store.isEnded('acc-2', 'circle-1', today), isFalse);

    await store.clearAllBut(null);
    expect(await store.isEnded('acc-1', 'circle-1', today), isFalse);
  });
}
