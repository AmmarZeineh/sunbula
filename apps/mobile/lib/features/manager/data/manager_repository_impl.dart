import 'package:dio/dio.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../../../core/domain/local_date.dart';
import '../../../core/network/api_failure.dart';
import '../../class_session/domain/student_gender.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';

typedef _Json = Map<String, Object?>;

/// [ManagerRepository] on the API.
///
/// The calls go through the API's Dio (its auth and errors) and read the
/// JSON directly: the generated client reads the add-student answer as the
/// replay only, which drops the invites of a first answer, and the inline
/// item types of the dashboard add nothing over the JSON.
class ManagerRepositoryImpl implements ManagerRepository {
  ManagerRepositoryImpl(SunbulaApi api) : _dio = api.dio;

  final Dio _dio;

  static const String _base = '/api/v1';

  /// What the generated client puts on a route that needs the access
  /// token; the auth interceptor reads it.
  static const Map<String, Object?> _bearer = {
    'secure': [
      {'type': 'http', 'scheme': 'bearer', 'name': 'bearer'},
    ],
  };

  @override
  Future<MosqueOverview> overview(String mosqueId) async {
    final json = await _get('/mosques/${_id(mosqueId)}/overview');
    return _read(() {
      final month = (json['month']! as String).split('-');
      return MosqueOverview(
        year: int.parse(month[0]),
        month: int.parse(month[1]),
        circles: [
          for (final c in _list(json['circles']))
            CircleSummary(
              circleId: c['circleId']! as String,
              name: c['name']! as String,
              teacherName: c['teacherName'] as String?,
              teacherPhone: c['teacherPhone']! as String,
              studentCount: (c['studentCount']! as num).toInt(),
              attendanceRate: (c['attendanceRate'] as num?)?.toDouble(),
              pagesRecited: (c['pagesRecited']! as num).toInt(),
            ),
        ],
      );
    });
  }

  @override
  Future<NeedsAttention> attention(String mosqueId) async {
    final json = await _get('/mosques/${_id(mosqueId)}/attention');
    return _read(
      () => NeedsAttention(
        silentStudents: [
          for (final s in _list(json['studentsWithoutRecitation']))
            SilentStudent(
              studentId: s['studentId']! as String,
              name: s['name']! as String,
              circleName: s['circleName']! as String,
              lastRecitationAt: _instantOrNull(s['lastRecitationAt']),
            ),
        ],
        frequentAbsences: [
          for (final s in _list(json['frequentAbsences']))
            AbsentStudent(
              studentId: s['studentId']! as String,
              name: s['name']! as String,
              circleName: s['circleName']! as String,
              absences: (s['absences']! as num).toInt(),
            ),
        ],
        missedSessions: [
          for (final s in _list(json['missedSessions']))
            MissedSession(
              circleId: s['circleId']! as String,
              circleName: s['name']! as String,
              date: LocalDate.parse(s['date']! as String),
            ),
        ],
      ),
    );
  }

  @override
  Future<List<Circle>> circles(String mosqueId) async {
    final json = await _getList('/mosques/${_id(mosqueId)}/circles');
    return _read(() => [for (final c in json) _circle(c)]);
  }

  @override
  Future<CircleWithInvite> createCircle(String mosqueId, NewCircle circle) =>
      _send('POST', '/mosques/${_id(mosqueId)}/circles', {
        'name': circle.name.trim(),
        'teacherPhone': circle.teacherPhone.trim(),
        'teacherName': circle.teacherName.trim(),
        'scheduleDays': circle.scheduleDays,
      }).then((json) => _read(() => _circleWithInvite(json)));

  @override
  Future<Circle> updateCircle(
    String circleId, {
    String? name,
    List<int>? scheduleDays,
  }) => _send('PATCH', '/circles/${_id(circleId)}', {
    'name': ?name?.trim(),
    'scheduleDays': ?scheduleDays,
  }).then((json) => _read(() => _circle(json)));

  @override
  Future<CircleWithInvite> replaceTeacher(
    String circleId, {
    required String phone,
    required String name,
  }) => _send('PUT', '/circles/${_id(circleId)}/teacher', {
    'teacherPhone': phone.trim(),
    'teacherName': name.trim(),
  }).then((json) => _read(() => _circleWithInvite(json)));

  @override
  Future<Invite> inviteTeacher(String circleId) => _send(
    'POST',
    '/circles/${_id(circleId)}/teacher/invite',
    null,
  ).then((json) => _read(() => _inviteOf(json)!));

  @override
  Future<List<MosqueStudent>> circleStudents(String circleId) async {
    final json = await _getList('/circles/${_id(circleId)}/students');
    return _read(() => [for (final s in json) _student(s)]);
  }

  @override
  Future<List<MosqueStudent>> mosqueStudents(String mosqueId) async {
    final json = await _getList('/mosques/${_id(mosqueId)}/students');
    return _read(() => [for (final s in json) _student(s)]);
  }

  @override
  Future<AddedStudent> addStudent(
    String circleId,
    NewStudent student, {
    required String idempotencyKey,
  }) async {
    final json = await _send('POST', '/circles/${_id(circleId)}/students', {
      'fullName': student.fullName.trim(),
      'gender': student.gender.wireName,
      'guardians': [
        for (final g in student.guardians)
          {'phone': g.phone.trim(), 'name': g.name.trim()},
      ],
      'idempotencyKey': idempotencyKey,
    });
    return _read(() {
      final added = _student(_map(json['student']));
      final invites = _list(json['invites']);
      if (json['replayed'] == true) {
        return StudentReplayed(added, [
          for (final i in invites) i['phone']! as String,
        ]);
      }
      return StudentCreated(added, [
        for (final i in invites)
          GuardianInvite(phone: i['phone']! as String, invite: _inviteOf(i)),
      ]);
    });
  }

  @override
  Future<List<StudentGuardian>> guardiansOf(String studentId) async {
    final json = await _get('/students/${_id(studentId)}');
    return _read(
      () => [
        for (final g in _list(json['guardians']))
          StudentGuardian(
            accountId: g['accountId']! as String,
            phone: g['phone']! as String,
            name: g['name'] as String?,
          ),
      ],
    );
  }

  @override
  Future<Invite> inviteGuardian(String studentId, String accountId) => _send(
    'POST',
    '/students/${_id(studentId)}/guardians/${_id(accountId)}/invite',
    null,
  ).then((json) => _read(() => _inviteOf(json)!));

  @override
  Future<TransferCode> transferCode(String studentId) =>
      _send('POST', '/students/${_id(studentId)}/transfer-codes', null).then(
        (json) => _read(
          () => TransferCode(
            code: json['code']! as String,
            expiresAt: DateTime.parse(json['expiresAt']! as String),
          ),
        ),
      );

  @override
  Future<MosqueStudent> redeemTransfer(
    String mosqueId, {
    required String code,
    required String circleId,
  }) => _send('POST', '/mosques/${_id(mosqueId)}/transfers', {
    'code': code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase(),
    'circleId': circleId,
  }).then((json) => _read(() => _student(_map(json['student']))));

  // --- Reading the answers.

  static Circle _circle(_Json c) => Circle(
    id: c['id']! as String,
    name: c['name']! as String,
    teacherAccountId: c['teacherAccountId']! as String,
    teacherPhone: c['teacherPhone']! as String,
    teacherName: c['teacherName'] as String?,
    scheduleDays: [
      for (final day in c['scheduleDays']! as List) (day as num).toInt(),
    ],
    archived: c['status'] == 'ARCHIVED',
  );

  static CircleWithInvite _circleWithInvite(_Json json) => CircleWithInvite(
    circle: _circle(_map(json['circle'])),
    invite: _inviteOf(json),
  );

  /// The invite in [json] (an `IssuedInviteDto` itself, or an object with
  /// `invite` or `inviteWithheld`), or null when it has none.
  static Invite? _inviteOf(_Json json) {
    if (json['inviteWithheld'] == true) {
      return const InviteWithheld();
    }
    final invite = json['invite'] is Map ? _map(json['invite']) : json;
    if (invite['code'] is! String) {
      return null;
    }
    return IssuedInvite(
      code: invite['code']! as String,
      expiresAt: DateTime.parse(invite['expiresAt']! as String),
      whatsappUrl: invite['whatsappUrl']! as String,
      message: invite['message']! as String,
    );
  }

  static MosqueStudent _student(_Json s) => MosqueStudent(
    id: s['id']! as String,
    fullName: s['fullName']! as String,
    gender: StudentGender.fromWire(s['gender']),
    active: s['status'] == 'ACTIVE',
    circleId: s['currentCircleId'] as String?,
  );

  static DateTime? _instantOrNull(Object? value) =>
      value is String ? DateTime.parse(value) : null;

  static _Json _map(Object? json) => (json! as Map).cast<String, Object?>();

  static List<_Json> _list(Object? json) => [
    for (final item in json! as List) _map(item),
  ];

  /// Runs [read]; an answer of the wrong shape is [ManagerUnexpected].
  static T _read<T>(T Function() read) {
    try {
      return read();
    } on TypeError {
      throw const ManagerUnexpected();
    } on FormatException {
      throw const ManagerUnexpected();
    } on ArgumentError {
      throw const ManagerUnexpected();
    }
  }

  // --- Requests.

  /// An id put in a path is escaped, so it cannot change the path.
  static String _id(String id) => Uri.encodeComponent(id);

  Future<_Json> _get(String path) async {
    final data = await _request('GET', path, null);
    return _read(() => _map(data));
  }

  Future<List<_Json>> _getList(String path) async {
    final data = await _request('GET', path, null);
    return _read(() => _list(data));
  }

  Future<_Json> _send(String method, String path, Object? body) async {
    final data = await _request(method, path, body);
    return _read(() => _map(data));
  }

  Future<Object?> _request(String method, String path, Object? body) async {
    try {
      final response = await _dio.request<Object?>(
        '$_base$path',
        data: body,
        options: Options(
          method: method,
          contentType: 'application/json',
          extra: _bearer,
        ),
      );
      return response.data;
    } on DioException catch (e) {
      throw switch (ApiFailure.fromDioException(e)) {
        NetworkFailure() => const ManagerOffline(),
        ServerFailure(:final code) => ManagerRefused(code),
        UnexpectedFailure() => const ManagerUnexpected(),
      };
    }
  }
}
