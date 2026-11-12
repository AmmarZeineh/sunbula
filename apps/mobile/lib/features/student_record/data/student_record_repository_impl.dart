import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../../../core/db/offline_cache.dart';
import '../../../core/domain/local_date.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/sync/outbox_item.dart';
import '../../../core/sync/outbox_repository.dart';
import '../../../core/sync/signed_in_account.dart';
import '../../../core/time/damascus_clock.dart';
import '../../class_session/domain/attendance_status.dart';
import '../../class_session/domain/recitation_grade.dart';
import '../../class_session/domain/student_gender.dart';
import '../../mushaf/domain/ayah_range.dart';
import '../../mushaf/domain/ayah_ref.dart';
import '../../mushaf/domain/mistake_mark.dart';
import '../../mushaf/domain/mushaf_repository.dart';
import '../../mushaf/domain/word_ref.dart';
import '../../recitation/domain/recitation_record.dart';
import '../domain/student_record.dart';
import '../domain/student_record_repository.dart';

/// [StudentRecordRepository] on the API, falling back to the teacher's
/// [OfflineCache] when the server cannot be reached.
///
/// Answers are turned into the API's JSON first, so the server's answer and
/// the phone's copy (kept as that JSON) are read by the same code. The
/// recitations still in the outbox are laid over the list either way: a
/// recitation saved offline shows the moment it is saved.
class StudentRecordRepositoryImpl implements StudentRecordRepository {
  StudentRecordRepositoryImpl({
    required SunbulaApi api,
    required this._cache,
    required this._outbox,
    required this._account,
    required this._clock,
    required this._mushaf,
  }) : _api = api,
       _students = api.getStudentsApi(),
       _progress = api.getProgressApi(),
       _recitations = api.getRecitationsApi(),
       _paper = api.getPaperHistoryApi(),
       _attendance = api.getAttendanceApi();

  final OfflineCache _cache;
  final OutboxRepository _outbox;
  final SignedInAccount _account;
  final DamascusClock _clock;

  /// Pages of queued recitations, which carry only their ayah range.
  final Future<MushafRepository> _mushaf;

  final SunbulaApi _api;
  final StudentsApi _students;
  final ProgressApi _progress;
  final RecitationsApi _recitations;
  final PaperHistoryApi _paper;
  final AttendanceApi _attendance;

  /// Recitations on the record's first page.
  static const int latestCount = 20;

  @override
  Future<StudentRecord> load(String studentId) async {
    final Json student;
    try {
      student = await _fetchStudent(studentId);
    } on NetworkFailure {
      return _fromCache(studentId);
    } on ApiFailure catch (failure) {
      throw _recordError(failure);
    }
    if (student['view'] == 'history') {
      return HistoryStudentRecord(
        studentId: studentId,
        fullName: student['fullName'] as String? ?? '',
        active: student['status'] != 'INACTIVE',
      );
    }
    final today = _clock.today();
    final Json progress;
    final Json page;
    final List<Json> paper;
    final List<Json> attendance;
    try {
      (progress, page, paper, attendance) = await (
        _fetchProgress(studentId),
        _fetchRecitations(studentId, null),
        _fetchPaper(studentId),
        _fetchAttendance(studentId, today.year, today.month),
      ).wait;
    } on ParallelWaitError<
      (Json?, Json?, List<Json>?, List<Json>?),
      (AsyncError?, AsyncError?, AsyncError?, AsyncError?)
    > catch (e) {
      final (a, b, c, d) = e.errors;
      final failures = [a, b, c, d].nonNulls.map((error) => error.error);
      // Offline part way through: the phone's copy, whole, rather than a
      // record with holes in it.
      if (failures.any((failure) => failure is NetworkFailure)) {
        return _fromCache(studentId);
      }
      throw _recordError(failures.first);
    }
    final queued = await _queued(studentId);
    return CurrentStudentRecord(
      studentId: studentId,
      fullName: student['fullName'] as String? ?? '',
      active: student['status'] != 'INACTIVE',
      gender: StudentGender.fromWire(student['gender']),
      since: _time(student['createdAt']),
      guardians: [
        for (final g in student['guardians'] as List? ?? const [])
          if (g case {'phone': final String phone, 'name': final Object? name})
            Guardian(name: name is String ? name : null, phone: phone),
      ],
      progress: _studentProgress(progress),
      paper: [
        for (final entry in paper)
          if (entry['status'] == 'ACTIVE') ?_portion(entry),
      ],
      recitations: _merged(_recitationsOf(page['items']), queued),
      moreRecitations: page['nextCursor'] is String,
      attendance: _attendanceDays(attendance),
      cachedAt: null,
    );
  }

  @override
  Future<RecitationPage> recitations(String studentId, {String? after}) =>
      _guard(() async {
        final page = await _fetchRecitations(studentId, after);
        final items = _recitationsOf(page['items']);
        return RecitationPage(
          // The queued ones are newer than any sent one: they lead the
          // first page.
          items: after == null
              ? _merged(items, await _queued(studentId))
              : items,
          next: page['nextCursor'] as String?,
        );
      });

  @override
  Future<RecordedRecitation> recitation(
    String studentId,
    String recitationId,
  ) async {
    try {
      final json = await _call(
        () => _recitations.recitationsControllerGet(id: _path(recitationId)),
        (dto) => _api.serializers.serializeWith(RecitationDto.serializer, dto),
      );
      if (json['studentId'] != studentId) {
        throw const RecordRefused('RECITATION_NOT_FOUND');
      }
      return _recitationOf(json) ?? (throw const RecordUnexpected());
    } on NetworkFailure {
      final accountId = _account.id;
      final cached = accountId == null
          ? null
          : await _cache.watchRecitations(accountId, studentId).first;
      for (final json in cached?.value ?? const <Json>[]) {
        if (json['id'] == recitationId) {
          if (_recitationOf(json) case final recitation?) {
            return recitation;
          }
        }
      }
      throw const RecordOffline();
    } on ApiFailure catch (failure) {
      throw _recordError(failure);
    }
  }

  @override
  Future<List<AttendanceDay>> attendance(
    String studentId, {
    required int year,
    required int month,
  }) => _guard(
    () async => _attendanceDays(await _fetchAttendance(studentId, year, month)),
  );

  /// The record from the phone's copy, as the teacher's prefetch left it.
  Future<StudentRecord> _fromCache(String studentId) async {
    final accountId = _account.id;
    if (accountId == null) {
      throw const RecordOffline();
    }
    final student = await _cache.studentOf(accountId, studentId);
    if (student == null) {
      throw const RecordOffline();
    }
    final progress = await _cache.watchProgress(accountId, studentId).first;
    final recitations = await _cache
        .watchRecitations(accountId, studentId)
        .first;
    // The oldest part decides how old the copy is.
    var cachedAt = student.fetchedAt;
    for (final at in [progress?.fetchedAt, recitations?.fetchedAt].nonNulls) {
      if (at.isBefore(cachedAt)) {
        cachedAt = at;
      }
    }
    return CurrentStudentRecord(
      studentId: studentId,
      fullName: student.value['fullName'] as String? ?? '',
      active: student.value['status'] != 'INACTIVE',
      gender: StudentGender.fromWire(student.value['gender']),
      since: _time(student.value['createdAt']),
      guardians: const [],
      progress: progress == null ? null : _studentProgress(progress.value),
      paper: const [],
      recitations: _merged(
        _recitationsOf(recitations?.value),
        await _queued(studentId),
      ),
      moreRecitations: false,
      attendance: null,
      cachedAt: cachedAt.toUtc(),
    );
  }

  /// The most entries one request may carry (the API's limit).
  static const int paperBatch = 30;

  @override
  Future<void> addPaper(String studentId, List<PaperPortion> portions) =>
      _guard(() async {
        // Sent in batches the API accepts; each is idempotent, so a batch
        // sent again after a failure adds nothing twice.
        for (var i = 0; i < portions.length; i += paperBatch) {
          final batch = portions.skip(i).take(paperBatch);
          await _call(
            () => _paper.paperHistoryControllerCreate(
              id: _path(studentId),
              createPaperHistoryDto: CreatePaperHistoryDto(
                (b) => b.entries.addAll([
                  for (final p in batch)
                    CreatePaperHistoryDtoEntriesInner(
                      (e) => e
                        ..kind = switch (p.kind) {
                          PaperKind.juz =>
                            CreatePaperHistoryDtoEntriesInnerKindEnum.JUZ,
                          PaperKind.surah =>
                            CreatePaperHistoryDtoEntriesInnerKindEnum.SURAH,
                        }
                        ..number = p.number,
                    ),
                ]),
              ),
            ),
            (dto) => _api.serializers.serializeWith(
              CreatePaperHistoryResponseDto.serializer,
              dto,
            ),
          );
        }
      });

  @override
  Future<void> removePaper(String entryId) => _guard(
    () => _call(
      () => _paper.paperHistoryControllerRevoke(entryId: _path(entryId)),
      (dto) =>
          _api.serializers.serializeWith(PaperHistoryEntryDto.serializer, dto),
    ),
  );

  // --- Requests, each answering the API's JSON.

  Future<Json> _fetchStudent(String studentId) async {
    try {
      final response = await _students.studentsControllerGet(
        id: _path(studentId),
      );
      final view = response.data?.oneOf.value;
      return switch (view) {
        final StudentDetailDto dto => _json(
          _api.serializers.serializeWith(StudentDetailDto.serializer, dto),
        ),
        final StudentHistoryViewDto dto => _json(
          _api.serializers.serializeWith(StudentHistoryViewDto.serializer, dto),
        ),
        _ => throw const UnexpectedFailure('no student in the answer'),
      };
    } on DioException catch (e) {
      throw ApiFailure.fromDioException(e);
    }
  }

  Future<Json> _fetchProgress(String studentId) => _call(
    () => _progress.progressControllerGet(id: _path(studentId)),
    (dto) => _api.serializers.serializeWith(StudentProgressDto.serializer, dto),
  );

  Future<Json> _fetchRecitations(String studentId, String? cursor) => _call(
    () => _recitations.recitationsControllerList(
      id: _path(studentId),
      cursor: cursor,
      limit: latestCount,
    ),
    (dto) => _api.serializers.serializeWith(RecitationPageDto.serializer, dto),
  );

  Future<List<Json>> _fetchPaper(String studentId) => _callList(
    () => _paper.paperHistoryControllerList(id: _path(studentId)),
    (dto) =>
        _api.serializers.serializeWith(PaperHistoryEntryDto.serializer, dto),
  );

  Future<List<Json>> _fetchAttendance(String studentId, int year, int month) =>
      _callList(
        () => _attendance.attendanceControllerListForStudent(
          id: _path(studentId),
          month: '$year-${month.toString().padLeft(2, '0')}',
        ),
        (dto) => _api.serializers.serializeWith(
          StudentAttendanceEntryDto.serializer,
          dto,
        ),
      );

  Future<Json> _call<T extends Object>(
    Future<Response<T>> Function() request,
    Object? Function(T dto) toJson,
  ) async {
    try {
      final data = (await request()).data;
      if (data == null) {
        throw const UnexpectedFailure('empty answer');
      }
      return _json(toJson(data));
    } on DioException catch (e) {
      throw ApiFailure.fromDioException(e);
    }
  }

  Future<List<Json>> _callList<T extends Object>(
    Future<Response<Iterable<T>>> Function() request,
    Object? Function(T dto) toJson,
  ) async {
    try {
      final data = (await request()).data;
      if (data == null) {
        throw const UnexpectedFailure('empty answer');
      }
      return [for (final item in data) _json(toJson(item))];
    } on DioException catch (e) {
      throw ApiFailure.fromDioException(e);
    }
  }

  /// Runs [action], turning an [ApiFailure] into its [RecordError].
  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on ApiFailure catch (failure) {
      throw _recordError(failure);
    }
  }

  static RecordError _recordError(Object? failure) => switch (failure) {
    NetworkFailure() => const RecordOffline(),
    ServerFailure(:final code) => RecordRefused(code),
    _ => const RecordUnexpected(),
  };

  /// The generated client puts path parameters in as they are; an id (one
  /// may come from a notification) is escaped so it cannot change the path.
  static String _path(String id) => Uri.encodeComponent(id);

  static Json _json(Object? json) => (json! as Map).cast<String, Object?>();

  // --- The outbox.

  /// [studentId]'s recitations still in the outbox, newest first.
  Future<List<RecordedRecitation>> _queued(String studentId) async {
    final accountId = _account.id;
    if (accountId == null) {
      return const [];
    }
    final mushaf = await _mushaf;
    return [
      for (final item in await _outbox.watchQueued().first)
        if (item.accountId == accountId &&
            item.kind == OutboxKind.recitation &&
            item.payload['studentId'] == studentId)
          ?_queuedRecitation(item.payload, mushaf),
    ]..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  /// A student's recitations, newest first: the sent ones and the queued
  /// ones, without a queued one the server already has (sent a moment ago;
  /// it is cached before it leaves the queue).
  static List<RecordedRecitation> _merged(
    List<RecordedRecitation> sent,
    List<RecordedRecitation> queued,
  ) {
    bool alreadySent(RecordedRecitation q) =>
        sent.any((s) => s.recordedAt == q.recordedAt && s.range == q.range);
    return [...sent, ...queued.where((q) => !alreadySent(q))]
      ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
  }

  // --- JSON to domain. What cannot be read is left out, not guessed.

  static StudentProgress? _studentProgress(Json json) {
    final pages = [
      for (final p in json['pages'] as List? ?? const [])
        Coverage.fromWire(p) ?? Coverage.none,
    ];
    final surahs = [
      for (final s in json['surahs'] as List? ?? const [])
        if (s case {'status': final Object? status})
          Coverage.fromWire(status) ?? Coverage.none,
    ];
    final sources = json['sources'];
    if (pages.length != 604 || surahs.length != 114) {
      return null;
    }
    return StudentProgress(
      memorizedWords: json['memorizedWords'] as int? ?? 0,
      totalWords: json['totalWords'] as int? ?? 0,
      percent: (json['percent'] as num?)?.toDouble() ?? 0,
      pages: pages,
      surahs: surahs,
      appWords: sources is Map ? sources['app'] as int? ?? 0 : 0,
      paperWords: sources is Map ? sources['paper'] as int? ?? 0 : 0,
    );
  }

  static PaperPortion? _portion(Json json) =>
      switch ((PaperKind.fromWire(json['kind']), json['number'])) {
        (final kind?, final int number) => PaperPortion(
          kind,
          number,
          entryId: json['id'] as String?,
        ),
        _ => null,
      };

  static List<RecordedRecitation> _recitationsOf(Object? items) => [
    for (final item in items as List? ?? const [])
      if (item is Map) ?_recitationOf(item.cast<String, Object?>()),
  ];

  /// A sent recitation (a `RecitationDto`), or null when it cannot be read.
  static RecordedRecitation? _recitationOf(Json json) {
    final range = _range(json);
    final recordedAt = _time(json['recordedAt']);
    final id = json['id'];
    if (id is! String || range == null || recordedAt == null) {
      return null;
    }
    return RecordedRecitation(
      id: id,
      range: range,
      pages: [
        for (final p in json['pages'] as List? ?? const [])
          if (p is int) p,
      ],
      grade: RecitationGrade.fromWire(json['grade']),
      note: _note(json['note']),
      mistakes: _mistakes(json['mistakes']),
      recordedAt: recordedAt,
      unsent: false,
    );
  }

  /// A queued recitation (the submit body), or null when it cannot be read.
  static RecordedRecitation? _queuedRecitation(
    Json json,
    MushafRepository mushaf,
  ) {
    final range = _range(json);
    final recordedAt = _time(json['recordedAt']);
    if (range == null || recordedAt == null) {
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
    return RecordedRecitation(
      id: null,
      range: range,
      pages: pages,
      grade: RecitationGrade.fromWire(json['grade']),
      note: _note(json['note']),
      mistakes: _mistakes(json['mistakes']),
      recordedAt: recordedAt,
      unsent: true,
    );
  }

  static List<RecitationMistake> _mistakes(Object? json) => [
    for (final m in json as List? ?? const [])
      if (m case {
        'surah': final int surah,
        'ayah': final int ayah,
        'word': final int word,
        'type': final Object? code,
      })
        if (MistakeType.fromCode(code) case final type?)
          (word: WordRef(surah, ayah, word), type: type),
  ];

  static List<AttendanceDay> _attendanceDays(List<Json> entries) {
    final days = <AttendanceDay>[];
    for (final entry in entries) {
      final status = AttendanceStatus.fromWire(entry['status']);
      final LocalDate date;
      try {
        date = LocalDate.parse(entry['date'] as String? ?? '');
      } on FormatException {
        continue;
      }
      if (status != null) {
        days.add(
          AttendanceDay(
            date: date,
            status: status,
            extra: entry['kind'] == 'EXTRA',
          ),
        );
      }
    }
    return days..sort((a, b) => a.date.compareTo(b.date));
  }

  static AyahRange? _range(Json json) {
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

  static String? _note(Object? note) =>
      note is String && note.trim().isNotEmpty ? note : null;

  static DateTime? _time(Object? iso) =>
      iso is String ? DateTime.tryParse(iso)?.toUtc() : null;
}
