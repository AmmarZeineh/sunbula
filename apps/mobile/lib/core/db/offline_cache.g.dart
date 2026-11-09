// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offline_cache.dart';

// ignore_for_file: type=lint
mixin _$OfflineCacheMixin on DatabaseAccessor<AppDatabase> {
  $CachedStudentsTable get cachedStudents => attachedDatabase.cachedStudents;
  $CachedProgressTable get cachedProgress => attachedDatabase.cachedProgress;
  $CachedRecitationsTable get cachedRecitations =>
      attachedDatabase.cachedRecitations;
  $CachedSessionsTable get cachedSessions => attachedDatabase.cachedSessions;
  OfflineCacheManager get managers => OfflineCacheManager(this);
}

class OfflineCacheManager {
  final _$OfflineCacheMixin _db;
  OfflineCacheManager(this._db);
  $$CachedStudentsTableTableManager get cachedStudents =>
      $$CachedStudentsTableTableManager(
        _db.attachedDatabase,
        _db.cachedStudents,
      );
  $$CachedProgressTableTableManager get cachedProgress =>
      $$CachedProgressTableTableManager(
        _db.attachedDatabase,
        _db.cachedProgress,
      );
  $$CachedRecitationsTableTableManager get cachedRecitations =>
      $$CachedRecitationsTableTableManager(
        _db.attachedDatabase,
        _db.cachedRecitations,
      );
  $$CachedSessionsTableTableManager get cachedSessions =>
      $$CachedSessionsTableTableManager(
        _db.attachedDatabase,
        _db.cachedSessions,
      );
}
