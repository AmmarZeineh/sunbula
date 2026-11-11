import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/network/dio_factory.dart';
import 'package:sunbula/core/storage/token_store.dart';
import 'package:sunbula/features/class_session/domain/student_gender.dart';
import 'package:sunbula/features/manager/data/manager_repository_impl.dart';
import 'package:sunbula/features/manager/domain/add_student.dart';
import 'package:sunbula/features/manager/domain/manager_models.dart';
import 'package:sunbula/features/manager/domain/manager_repository.dart';

import '../../../helpers/fake_http_adapter.dart';
import '../../../helpers/memory_token_store.dart';

const _invite = {
  'code': 'ABCD2345',
  'expiresAt': '2026-11-17T09:00:00.000Z',
  'whatsappUrl': 'https://wa.me/963944000111?text=hello',
  'message': 'hello',
};

const _circle = {
  'id': 'circle-1',
  'mosqueId': 'mosque-1',
  'name': 'حلقة الفجر',
  'teacherAccountId': 'acc-9',
  'teacherPhone': '+963944000111',
  'teacherName': null,
  'scheduleDays': [0, 2, 4],
  'status': 'ACTIVE',
  'createdAt': '2026-11-01T09:00:00.000Z',
  'archivedAt': null,
};

const _student = {
  'id': 'student-1',
  'fullName': 'عمر يوسف',
  'gender': 'MALE',
  'status': 'ACTIVE',
  'currentCircleId': 'circle-1',
  'currentMosqueId': 'mosque-1',
  'createdAt': '2026-11-01T09:00:00.000Z',
};

void main() {
  late List<RequestOptions> requests;
  late Future<FakeReply> Function(RequestOptions request) answer;
  late ManagerRepositoryImpl repository;

  setUp(() {
    requests = [];
    answer = (_) async => const FakeReply(404);
    final api = createSunbulaApi(
      baseUrl: 'https://api.test',
      tokenStore: MemoryTokenStore(
        const AuthTokens(accessToken: 'access-1', refreshToken: 'refresh-1'),
      ),
      onSessionExpired: () {},
      httpClientAdapter: FakeHttpAdapter((request) {
        requests.add(request);
        return answer(request);
      }),
    );
    repository = ManagerRepositoryImpl(api);
  });

  test('reads the overview, sending the access token', () async {
    answer = (_) async => const FakeReply(200, {
      'month': '2026-11',
      'circles': [
        {
          'circleId': 'circle-1',
          'name': 'حلقة الفجر',
          'teacherName': 'محمود',
          'teacherPhone': '+963944000111',
          'studentCount': 12,
          'attendanceRate': 0.875,
          'pagesRecited': 40,
        },
        {
          'circleId': 'circle-2',
          'name': 'حلقة العصر',
          'teacherName': null,
          'teacherPhone': '+963944000222',
          'studentCount': 0,
          'attendanceRate': null,
          'pagesRecited': 0,
        },
      ],
    });

    final overview = await repository.overview('mosque-1');

    expect(requests.single.path, '/api/v1/mosques/mosque-1/overview');
    expect(authorizationOf(requests.single), 'Bearer access-1');
    expect((overview.year, overview.month), (2026, 11));
    expect(overview.circles.first.attendanceRate, 0.875);
    expect(overview.circles.last.teacherName, isNull);
    expect(overview.circles.last.attendanceRate, isNull);
  });

  test('reads what needs follow-up', () async {
    answer = (_) async => const FakeReply(200, {
      'studentsWithoutRecitation': [
        {
          'studentId': 's1',
          'name': 'عمر',
          'circleName': 'الفجر',
          'lastRecitationAt': null,
        },
      ],
      'frequentAbsences': [
        {
          'studentId': 's2',
          'name': 'سارة',
          'circleName': 'العصر',
          'absences': 4,
        },
      ],
      'missedSessions': [
        {'circleId': 'c1', 'name': 'الفجر', 'date': '2026-11-08'},
      ],
    });

    final attention = await repository.attention('mosque-1');

    expect(attention.count, 3);
    expect(attention.silentStudents.single.lastRecitationAt, isNull);
    expect(attention.frequentAbsences.single.absences, 4);
    expect(attention.missedSessions.single.date, LocalDate.parse('2026-11-08'));
  });

  test('a new circle carries its teacher invite', () async {
    answer = (_) async =>
        const FakeReply(201, {'circle': _circle, 'invite': _invite});

    final created = await repository.createCircle(
      'mosque-1',
      NewCircle(
        name: ' حلقة الفجر ',
        teacherPhone: '0944 000 111',
        teacherName: 'محمود',
        scheduleDays: const [0, 2, 4],
      ),
    );

    expect(requests.single.method, 'POST');
    expect(requests.single.data, {
      'name': 'حلقة الفجر',
      'teacherPhone': '0944 000 111',
      'teacherName': 'محمود',
      'scheduleDays': [0, 2, 4],
    });
    expect(created.circle.scheduleDays, [0, 2, 4]);
    final invite = created.invite! as IssuedInvite;
    expect(invite.whatsappUrl, startsWith('https://wa.me/'));
    expect(invite.expiresAt, DateTime.utc(2026, 11, 17, 9));
  });

  test('inviteWithheld is an invite withheld, never a code', () async {
    answer = (_) async =>
        const FakeReply(200, {'circle': _circle, 'inviteWithheld': true});

    final replaced = await repository.replaceTeacher(
      'circle-1',
      phone: '0944000111',
      name: 'محمود',
    );

    expect(requests.single.method, 'PUT');
    expect(replaced.invite, isA<InviteWithheld>());
  });

  test('a renamed circle sends only what changed', () async {
    answer = (_) async => const FakeReply(200, _circle);

    await repository.updateCircle('circle-1', name: 'حلقة الفجر');

    expect(requests.single.method, 'PATCH');
    expect(requests.single.data, {'name': 'حلقة الفجر'});
  });

  test('a new student answers each guardian invite', () async {
    answer = (_) async => const FakeReply(201, {
      'replayed': false,
      'student': _student,
      'invites': [
        {'phone': '+963944000111', 'invite': _invite},
        {'phone': '+963944000222', 'inviteWithheld': true},
      ],
    });

    final added = await repository.addStudent(
      'circle-1',
      NewStudent(
        fullName: 'عمر يوسف',
        gender: StudentGender.male,
        guardians: const [
          NewGuardian(phone: '0944000111', name: 'يوسف'),
          NewGuardian(phone: '0944000222', name: 'مريم'),
        ],
      ),
      idempotencyKey: 'key-1',
    );

    final body = requests.single.data as Map;
    expect(body['idempotencyKey'], 'key-1');
    expect(body['gender'], 'MALE');
    expect(body['guardians'], hasLength(2));
    final created = added as StudentCreated;
    expect(created.student.fullName, 'عمر يوسف');
    expect(created.invites.first.invite, isA<IssuedInvite>());
    expect(created.invites.last.invite, isA<InviteWithheld>());
  });

  test('a replayed student lists the guardian numbers only', () async {
    answer = (_) async => const FakeReply(200, {
      'replayed': true,
      'student': _student,
      'invites': [
        {'phone': '+963944000111'},
      ],
    });

    final added = await repository.addStudent(
      'circle-1',
      NewStudent(
        fullName: 'عمر يوسف',
        gender: StudentGender.male,
        guardians: const [NewGuardian(phone: '0944000111', name: 'يوسف')],
      ),
      idempotencyKey: 'key-1',
    );

    expect((added as StudentReplayed).guardianPhones, ['+963944000111']);
  });

  test('create student retry uses same idempotencyKey', () async {
    var calls = 0;
    answer = (_) async {
      calls++;
      if (calls == 1) {
        throw DioException.connectionError(
          requestOptions: RequestOptions(),
          reason: 'offline',
        );
      }
      return const FakeReply(200, {
        'replayed': true,
        'student': _student,
        'invites': <Object?>[],
      });
    };
    var issued = 0;
    final add = AddStudent(repository, newKey: () => 'key-${++issued}');
    NewStudent omar() => NewStudent(
      fullName: 'عمر يوسف',
      gender: StudentGender.male,
      guardians: const [NewGuardian(phone: '0944000111', name: 'يوسف')],
    );

    await expectLater(add('circle-1', omar()), throwsA(isA<ManagerOffline>()));
    await add('circle-1', omar());
    await add(
      'circle-1',
      NewStudent(
        fullName: 'عمر يوسف الحلبي',
        gender: StudentGender.male,
        guardians: const [NewGuardian(phone: '0944000111', name: 'يوسف')],
      ),
    );

    final keys = [for (final r in requests) (r.data as Map)['idempotencyKey']];
    expect(keys, ['key-1', 'key-1', 'key-2']);
  });

  test('a guardian invite is reissued by account', () async {
    answer = (_) async => const FakeReply(201, _invite);

    final invite = await repository.inviteGuardian('student-1', 'acc-2');

    expect(
      requests.single.path,
      '/api/v1/students/student-1/guardians/acc-2/invite',
    );
    expect((invite as IssuedInvite).code, 'ABCD2345');
  });

  test('a transfer code comes with its expiry', () async {
    answer = (_) async => const FakeReply(201, {
      'code': 'XY7K2M9Q',
      'expiresAt': '2026-11-12T09:00:00.000Z',
    });

    final code = await repository.transferCode('student-1');

    expect(code.code, 'XY7K2M9Q');
    expect(code.expiresAt, DateTime.utc(2026, 11, 12, 9));
  });

  test('a transfer is redeemed with the code as typed, cleaned', () async {
    answer = (_) async => const FakeReply(201, {'student': _student});

    final student = await repository.redeemTransfer(
      'mosque-1',
      code: 'xy7k-2m9q',
      circleId: 'circle-1',
    );

    expect(requests.single.data, {'code': 'XY7K2M9Q', 'circleId': 'circle-1'});
    expect(student.circleId, 'circle-1');
  });

  test('errors are offline, refused with the code, or unexpected', () async {
    answer = (request) async => throw DioException.connectionError(
      requestOptions: request,
      reason: 'offline',
    );
    await expectLater(
      repository.circles('mosque-1'),
      throwsA(isA<ManagerOffline>()),
    );

    answer = (_) async => FakeReply.error(403, 'NOT_ALLOWED');
    await expectLater(
      repository.circles('mosque-1'),
      throwsA(const ManagerRefused('NOT_ALLOWED')),
    );

    answer = (_) async => const FakeReply(200, {'not': 'a list'});
    await expectLater(
      repository.circles('mosque-1'),
      throwsA(isA<ManagerUnexpected>()),
    );
  });

  test('ids are escaped in the path', () async {
    answer = (_) async => const FakeReply(200, <Object?>[]);

    await repository.circleStudents('a/b');

    expect(requests.single.path, '/api/v1/circles/a%2Fb/students');
  });
}
