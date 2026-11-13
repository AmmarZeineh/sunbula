// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ended_sessions_store.dart';

// ignore_for_file: type=lint
mixin _$EndedSessionsStoreMixin on DatabaseAccessor<AppDatabase> {
  $EndedSessionsTable get endedSessions => attachedDatabase.endedSessions;
  EndedSessionsStoreManager get managers => EndedSessionsStoreManager(this);
}

class EndedSessionsStoreManager {
  final _$EndedSessionsStoreMixin _db;
  EndedSessionsStoreManager(this._db);
  $$EndedSessionsTableTableManager get endedSessions =>
      $$EndedSessionsTableTableManager(_db.attachedDatabase, _db.endedSessions);
}
