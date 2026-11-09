import 'package:drift/drift.dart';

import '../../sync/outbox_item.dart';
import 'utc_instant.dart';

/// The outbound queue: every class write recorded on the phone, waiting to
/// reach the server (see `OutboxRepository`).
@DataClassName('OutboxRow')
@TableIndex(
  name: 'outbox_items_account_created',
  columns: {#accountId, #createdAt},
)
class OutboxItems extends Table {
  /// A UUID made on the phone.
  TextColumn get id => text()();

  /// The account that recorded it; only that account ever sends it.
  TextColumn get accountId => text()();

  TextColumn get kind => textEnum<OutboxKind>()();

  /// The request, as JSON (see `OutboxKind`).
  TextColumn get payloadJson => text()();

  /// When it was queued, unique and increasing: the order it is sent in.
  IntColumn get createdAt => integer().map(const UtcInstant())();

  /// Failed attempts so far, for the backoff.
  IntColumn get attempts => integer().withDefault(const Constant(0))();

  /// Not to be sent before then; null when it may go now.
  IntColumn get nextAttemptAt => integer().map(const UtcInstant()).nullable()();

  /// The API error code of the last failed attempt, if any.
  TextColumn get lastErrorCode => text().nullable()();

  TextColumn get state => textEnum<OutboxState>()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
