import 'package:drift/drift.dart';

import '../domain/local_date.dart';
import 'app_database.dart';
import 'tables/ended_sessions.dart';

part 'ended_sessions_store.g.dart';

/// Which classes the teacher ended on this phone (owner, 2026-11-13).
///
/// A fact of the phone, not of the server: it is never queued or sent, and
/// it is not part of the offline cache, which only holds what the server
/// said. Like every other row it belongs to one account, and is removed with
/// that account's data at sign-out. A row is looked up by its date, so a
/// class is open again the next day without anything being deleted.
@DriftAccessor(tables: [EndedSessions])
class EndedSessionsStore extends DatabaseAccessor<AppDatabase>
    with _$EndedSessionsStoreMixin {
  EndedSessionsStore(super.attachedDatabase);

  /// Marks [circleId]'s class on [date] as ended, and forgets the account's
  /// earlier days, which nothing reads any more.
  Future<void> end(
    String accountId,
    String circleId,
    LocalDate date, {
    required DateTime endedAt,
  }) => transaction(() async {
    await (delete(endedSessions)..where(
          (t) =>
              t.accountId.equals(accountId) &
              t.date.isSmallerThanValue(date.toString()),
        ))
        .go();
    await into(endedSessions).insertOnConflictUpdate(
      EndedSessionsCompanion.insert(
        accountId: accountId,
        circleId: circleId,
        date: date.toString(),
        endedAt: endedAt,
      ),
    );
  });

  /// Opens [circleId]'s class on [date] again.
  Future<void> reopen(String accountId, String circleId, LocalDate date) =>
      _row(accountId, circleId, date).go();

  /// Whether [circleId]'s class on [date] was ended.
  Future<bool> isEnded(
    String accountId,
    String circleId,
    LocalDate date,
  ) async {
    final row =
        await (select(endedSessions)..where(
              (t) =>
                  t.accountId.equals(accountId) &
                  t.circleId.equals(circleId) &
                  t.date.equals(date.toString()),
            ))
            .getSingleOrNull();
    return row != null;
  }

  /// Fires after every change to what is ended.
  Stream<void> watchWrites() =>
      attachedDatabase.tableUpdates(TableUpdateQuery.onTable(endedSessions));

  /// Removes what [accountId] ended (at sign-out).
  Future<void> clearAccount(String accountId) =>
      (delete(endedSessions)..where((t) => t.accountId.equals(accountId))).go();

  /// Removes what any account but [keep] ended (the signed-in account, or
  /// null for none): at launch, what a sign-out whose clear failed left
  /// behind.
  Future<void> clearAllBut(String? keep) =>
      (delete(endedSessions)..where(
            (t) => keep == null
                ? const Constant(true)
                : t.accountId.equals(keep).not(),
          ))
          .go();

  DeleteStatement<$EndedSessionsTable, EndedSessionRow> _row(
    String accountId,
    String circleId,
    LocalDate date,
  ) => delete(endedSessions)
    ..where(
      (t) =>
          t.accountId.equals(accountId) &
          t.circleId.equals(circleId) &
          t.date.equals(date.toString()),
    );
}
