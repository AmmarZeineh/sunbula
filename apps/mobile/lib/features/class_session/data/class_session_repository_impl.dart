import 'dart:async';

import 'package:uuid/uuid.dart';

import '../../../core/db/ended_sessions_store.dart';
import '../../../core/db/offline_cache.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/sync/outbox_item.dart';
import '../../../core/sync/outbox_payloads.dart';
import '../../../core/sync/outbox_repository.dart';
import '../../../core/sync/signed_in_account.dart';
import '../../../core/time/damascus_clock.dart';
import '../../mushaf/domain/ayah_range.dart';
import '../../mushaf/domain/ayah_ref.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/attendance_status.dart';
import '../domain/class_session.dart';
import '../domain/class_session_repository.dart';
import '../domain/recitation_grade.dart';
import '../domain/student_gender.dart';

/// [ClassSessionRepository] over the [OfflineCache], the outbox and the
/// [EndedSessionsStore].
///
/// The day is built from the cache (the roster, the day's sheet, each
/// student's latest recitations) with the outbox laid over it: a queued
/// attendance record replaces the cached status (the newest queued one wins,
/// in queue order), and a queued recitation joins the student's
/// recitations. Whether the day was ended comes from the phone alone. It is
/// built again on every write to any of them, so a record shows the moment
/// it is saved, offline or not, and stays the same when it is sent.
class ClassSessionRepositoryImpl implements ClassSessionRepository {
  ClassSessionRepositoryImpl({
    required this._cache,
    required this._outbox,
    required this._ended,
    required this._account,
    required this._clock,
    required this._mushaf,
    String Function()? newId,
  }) : _newId = newId ?? const Uuid().v4;

  final OfflineCache _cache;
  final OutboxRepository _outbox;
  final EndedSessionsStore _ended;
  final SignedInAccount _account;
  final DamascusClock _clock;

  /// Pages of queued recitations, which carry only their ayah range.
  final Future<MushafRepository> _mushaf;
  final String Function() _newId;

  @override
  Stream<ClassSession?> watchToday(String circleId) {
    late final StreamController<ClassSession?> controller;
    final subscriptions = <StreamSubscription<Object?>>[];
    var queued = const <OutboxItem>[];
    var queuedSeen = false;
    var cacheSeen = false;
    // One build at a time; a change during a build asks for one more.
    var building = false;
    var buildAgain = false;

    Future<void> rebuild() async {
      if (!queuedSeen || !cacheSeen) {
        return;
      }
      if (building) {
        buildAgain = true;
        return;
      }
      building = true;
      try {
        do {
          buildAgain = false;
          final session = await _build(circleId, queued);
          if (!controller.isClosed) {
            controller.add(session);
          }
        } while (buildAgain && !controller.isClosed);
      } catch (error, stack) {
        if (!controller.isClosed) {
          controller.addError(error, stack);
        }
      } finally {
        building = false;
      }
    }

    controller = StreamController<ClassSession?>(
      onListen: () {
        subscriptions
          ..add(
            _outbox.watchQueued().listen((items) {
              queued = items;
              queuedSeen = true;
              unawaited(rebuild());
            }, onError: controller.addError),
          )
          ..add(
            _cache.watchWrites().listen((_) {
              cacheSeen = true;
              unawaited(rebuild());
            }, onError: controller.addError),
          )
          ..add(
            _ended.watchWrites().listen(
              (_) => unawaited(rebuild()),
              onError: controller.addError,
            ),
          );
      },
      onCancel: () async {
        for (final s in subscriptions) {
          await s.cancel();
        }
        await controller.close();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> saveAttendance(
    ClassSession session,
    Map<String, AttendanceStatus> marks,
  ) async {
    final current = {for (final s in session.students) s.id: s.status};
    final recordedAt = _clock.nowUtc();
    final records = [
      for (final MapEntry(key: studentId, value: status) in marks.entries)
        if (current.containsKey(studentId) && current[studentId] != status)
          {
            // A new id for every changed record: the server answers a
            // repeated one as the earlier record.
            'clientRecordId': _newId(),
            'studentId': studentId,
            'status': status.wireName,
            'recordedAt': recordedAt.toIso8601String(),
          },
    ];
    if (records.isEmpty) {
      return;
    }
    for (var start = 0; start < records.length; start += attendanceMaxRecords) {
      final end = start + attendanceMaxRecords < records.length
          ? start + attendanceMaxRecords
          : records.length;
      await _outbox.enqueue(OutboxKind.attendance, {
        'circleId': session.circleId,
        'date': session.date.toString(),
        'records': records.sublist(start, end),
      });
    }
  }

  @override
  Future<void> end(ClassSession session) async {
    final accountId = _account.id;
    if (accountId == null) {
      return;
    }
    await _ended.end(
      accountId,
      session.circleId,
      session.date,
      endedAt: _clock.nowUtc(),
    );
  }

  @override
  Future<void> reopen(ClassSession session) async {
    final accountId = _account.id;
    if (accountId == null) {
      return;
    }
    await _ended.reopen(accountId, session.circleId, session.date);
  }

  Future<ClassSession?> _build(String circleId, List<OutboxItem> queued) async {
    final accountId = _account.id;
    if (accountId == null) {
      return null;
    }
    final date = _clock.today();
    final roster = await _cache.watchStudents(accountId, circleId).first;
    if (roster == null) {
      return null;
    }
    final sheet = await _cache.watchSheet(accountId, circleId, date).first;
    final ids = [
      for (final s in roster.value)
        if (s['id'] case final String id) id,
    ];
    final cachedRecitations = await _cache.recitationsOf(accountId, ids);
    final ended = await _ended.isEnded(accountId, circleId, date);
    final mushaf = await _mushaf;

    // The cached status of each student, then the queued ones over it.
    final status = <String, AttendanceStatus>{};
    final statusUnsent = <String>{};
    if (sheet?.value['students'] case final List<Object?> students) {
      for (final s in students) {
        if (s case {'id': final String id, 'status': final Object? wire}) {
          if (AttendanceStatus.fromWire(wire) case final value?) {
            status[id] = value;
          }
        }
      }
    }
    final queuedRecitations = <String, List<StudentRecitation>>{};
    for (final item in queued) {
      if (item.accountId != accountId) {
        continue;
      }
      switch (item.kind) {
        case OutboxKind.attendance:
          final payload = _attendanceOf(item);
          if (payload == null ||
              payload.circleId != circleId ||
              payload.date != date) {
            continue;
          }
          for (final r in payload.records) {
            if (AttendanceStatus.fromWire(r.status) case final value?) {
              status[r.studentId] = value;
              statusUnsent.add(r.studentId);
            }
          }
        case OutboxKind.recitation:
          if (_queuedRecitation(item.payload, mushaf) case (
            final studentId,
            final recitation,
          )) {
            (queuedRecitations[studentId] ??= []).add(recitation);
          }
      }
    }

    return ClassSession(
      circleId: circleId,
      date: date,
      fetchedAt: roster.fetchedAt,
      ended: ended,
      students: [
        for (final s in roster.value)
          if (s['id'] case final String id)
            _student(
              s,
              id,
              status: status[id],
              statusUnsent: statusUnsent.contains(id),
              recitations: _merged(
                cached: [
                  for (final r in cachedRecitations[id] ?? const <Json>[])
                    ?_cachedRecitation(r),
                ],
                queued: queuedRecitations[id] ?? const [],
              ),
              date: date,
            ),
      ],
    );
  }

  SessionStudent _student(
    Json json,
    String id, {
    required AttendanceStatus? status,
    required bool statusUnsent,
    required List<StudentRecitation> recitations,
    required LocalDate date,
  }) {
    // Oldest first.
    final today = [
      for (final r in recitations.reversed)
        if (_clock.dateOf(r.recordedAt) == date) r,
    ];
    return SessionStudent(
      id: id,
      fullName: json['fullName'] as String? ?? '',
      gender: StudentGender.fromWire(json['gender']),
      status: status,
      statusUnsent: statusUnsent,
      lastRecitation: recitations.firstOrNull,
      recitedToday: today,
    );
  }

  /// A student's recitations, newest first: the cached ones and the queued
  /// ones, without a queued one already in the cache (sent a moment ago; it
  /// is cached before it leaves the queue).
  static List<StudentRecitation> _merged({
    required List<StudentRecitation> cached,
    required List<StudentRecitation> queued,
  }) {
    bool inCache(StudentRecitation q) =>
        cached.any((c) => c.recordedAt == q.recordedAt && c.range == q.range);
    return [...cached, ...queued.where((q) => !inCache(q))]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  static AttendancePayload? _attendanceOf(OutboxItem item) {
    try {
      return AttendancePayload.fromJson(item.payload);
    } on FormatException {
      return null;
    }
  }

  /// A cached recitation (a `RecitationDto`), or null when it cannot be read.
  static StudentRecitation? _cachedRecitation(Json json) {
    final range = _range(json);
    final recordedAt = DateTime.tryParse(json['recordedAt'] as String? ?? '');
    if (range == null || recordedAt == null) {
      return null;
    }
    return StudentRecitation(
      range: range,
      pages: [
        for (final p in json['pages'] as List? ?? const [])
          if (p is int) p,
      ],
      grade: RecitationGrade.fromWire(json['grade']),
      recordedAt: recordedAt.toUtc(),
      unsent: false,
    );
  }

  /// A queued recitation's student and recitation, or null when it cannot
  /// be read.
  static (String, StudentRecitation)? _queuedRecitation(
    Map<String, Object?> json,
    MushafRepository mushaf,
  ) {
    final studentId = json['studentId'];
    final range = _range(json);
    final recordedAt = DateTime.tryParse(json['recordedAt'] as String? ?? '');
    if (studentId is! String || range == null || recordedAt == null) {
      return null;
    }
    final List<int> pages;
    try {
      pages = [
        for (
          var p = mushaf.pageOf(range.from);
          p <= mushaf.pageOf(range.to);
          p++
        )
          p,
      ];
    } on ArgumentError {
      return null;
    }
    return (
      studentId,
      StudentRecitation(
        range: range,
        pages: pages,
        grade: RecitationGrade.fromWire(json['grade']),
        recordedAt: recordedAt.toUtc(),
        unsent: true,
      ),
    );
  }

  static AyahRange? _range(Map<String, Object?> json) {
    AyahRef? ref(Object? value) => switch (value) {
      {'surah': final int surah, 'ayah': final int ayah} => AyahRef(
        surah,
        ayah,
      ),
      _ => null,
    };
    final from = ref(json['from']);
    final to = ref(json['to']);
    if (from == null || to == null || to < from) {
      return null;
    }
    return AyahRange(from, to);
  }
}
