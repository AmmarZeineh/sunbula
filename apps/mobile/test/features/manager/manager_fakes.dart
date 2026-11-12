import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/di.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/platform/external_links.dart';
import 'package:sunbula/features/class_session/domain/student_gender.dart';
import 'package:sunbula/features/manager/domain/circle_following.dart';
import 'package:sunbula/features/manager/domain/manager_models.dart';
import 'package:sunbula/features/manager/domain/manager_repository.dart';

const mosqueId = 'mosque-1';

CircleSummary summaryOf(
  String id,
  String name, {
  String? teacher = 'خالد',
  int students = 12,
  double? rate = 0.92,
}) => CircleSummary(
  circleId: id,
  name: name,
  teacherName: teacher,
  teacherPhone: '+963944000111',
  studentCount: students,
  attendanceRate: rate,
  pagesRecited: 40,
);

Circle circleOf(String id, String name, {List<int> days = const [6, 1, 3]}) =>
    Circle(
      id: id,
      name: name,
      teacherAccountId: 'teacher-$id',
      teacherPhone: '+963944000111',
      teacherName: 'أحمد سعيد',
      scheduleDays: days,
      archived: false,
    );

MosqueStudent studentOf(
  String id,
  String name, {
  String? circleId = 'circle-1',
  bool active = true,
}) => MosqueStudent(
  id: id,
  fullName: name,
  gender: StudentGender.male,
  active: active,
  circleId: circleId,
);

IssuedInvite inviteOf(String code) => IssuedInvite(
  code: code,
  expiresAt: DateTime.utc(2026, 11, 17, 9),
  whatsappUrl: 'https://wa.me/963944000111?text=$code',
  message: 'رمزك $code',
);

/// The mockups' mosque: four circles this month and three things to follow.
class FakeManagerRepository implements ManagerRepository {
  FakeManagerRepository();

  MosqueOverview overviewAnswer = MosqueOverview(
    year: 2026,
    month: 11,
    circles: [
      summaryOf('circle-1', 'حلقة الفجر', rate: 0.92),
      summaryOf(
        'circle-2',
        'حلقة العصر',
        teacher: 'سامر',
        students: 15,
        rate: 0.81,
      ),
      summaryOf(
        'circle-3',
        'حلقة المغرب',
        teacher: 'يوسف',
        students: 11,
        rate: 0.67,
      ),
      summaryOf(
        'circle-4',
        'حلقة الجمعة',
        teacher: null,
        students: 14,
        rate: null,
      ),
    ],
  );

  NeedsAttention attentionAnswer = NeedsAttention(
    silentStudents: [
      SilentStudent(
        studentId: 's-zaid',
        name: 'زيد محمد',
        circleName: 'حلقة الفجر',
        lastRecitationAt: DateTime.utc(2026, 10, 25, 8),
      ),
    ],
    frequentAbsences: const [
      AbsentStudent(
        studentId: 's-sami',
        name: 'سامي نور',
        circleName: 'حلقة العصر',
        absences: 4,
      ),
    ],
    missedSessions: [
      MissedSession(
        circleId: 'circle-3',
        circleName: 'حلقة المغرب',
        date: LocalDate(2026, 11, 8),
      ),
    ],
  );

  List<Circle> circlesAnswer = [
    circleOf('circle-1', 'حلقة الفجر'),
    circleOf('circle-2', 'حلقة العصر', days: [0, 2, 4]),
  ];

  List<MosqueStudent> studentsAnswer = [
    studentOf('s-omar', 'عمر يوسف'),
    studentOf('s-ahmad', 'أحمد خالد'),
    studentOf('s-sami', 'سامي نور', circleId: 'circle-2'),
    studentOf('s-old', 'مصطفى علي', circleId: null, active: false),
  ];

  /// Answers of [addStudent], in order; the last one repeats.
  List<FutureOr<AddedStudent> Function()> addAnswers = [];
  CircleWithInvite? circleAnswer;
  TransferCode transferAnswer = TransferCode(
    code: 'XY7K2M9Q',
    expiresAt: DateTime.utc(2026, 11, 12, 9),
  );

  /// Makes every call fail with it.
  ManagerError? failWith;

  final List<String> calls = [];
  final List<String> keys = [];
  final List<NewStudent> added = [];

  Future<T> _answer<T>(String call, FutureOr<T> Function() answer) async {
    calls.add(call);
    final failure = failWith;
    if (failure != null) {
      throw failure;
    }
    return answer();
  }

  @override
  Future<MosqueOverview> overview(String mosqueId) =>
      _answer('overview', () => overviewAnswer);

  @override
  Future<NeedsAttention> attention(String mosqueId) =>
      _answer('attention', () => attentionAnswer);

  @override
  Future<List<Circle>> circles(String mosqueId) =>
      _answer('circles', () => circlesAnswer);

  @override
  Future<CircleWithInvite> createCircle(String mosqueId, NewCircle circle) =>
      _answer(
        'createCircle ${circle.name}',
        () =>
            circleAnswer ??
            CircleWithInvite(
              circle: circleOf('circle-new', circle.name),
              invite: inviteOf('H4TQ8M2W'),
            ),
      );

  @override
  Future<Circle> updateCircle(
    String circleId, {
    String? name,
    List<int>? scheduleDays,
  }) => _answer(
    'updateCircle $circleId $name $scheduleDays',
    () => circleOf(circleId, name ?? 'حلقة', days: scheduleDays ?? const []),
  );

  @override
  Future<CircleWithInvite> replaceTeacher(
    String circleId, {
    required String phone,
    required String name,
  }) => _answer(
    'replaceTeacher $circleId $name',
    () =>
        circleAnswer ??
        CircleWithInvite(
          circle: circleOf(circleId, 'حلقة الفجر'),
          invite: const InviteWithheld(),
        ),
  );

  @override
  Future<Invite> inviteTeacher(String circleId) =>
      _answer('inviteTeacher', () => inviteOf('T3ACH3R1'));

  @override
  Future<List<MosqueStudent>> circleStudents(String circleId) =>
      _answer('circleStudents', () => studentsAnswer);

  @override
  Future<List<MosqueStudent>> mosqueStudents(String mosqueId) =>
      _answer('mosqueStudents', () => studentsAnswer);

  @override
  Future<AddedStudent> addStudent(
    String circleId,
    NewStudent student, {
    required String idempotencyKey,
  }) {
    keys.add(idempotencyKey);
    added.add(student);
    final answer = addAnswers.isEmpty
        ? () => StudentCreated(studentOf('s-new', student.fullName), [
            for (final g in student.guardians)
              GuardianInvite(phone: g.phone, invite: inviteOf('H4TQ8M2W')),
          ])
        : addAnswers.length == 1
        ? addAnswers.single
        : addAnswers.removeAt(0);
    return _answer('addStudent', answer);
  }

  @override
  Future<List<StudentGuardian>> guardiansOf(String studentId) => _answer(
    'guardiansOf $studentId',
    () => const [
      StudentGuardian(
        accountId: 'g-1',
        phone: '+963933456789',
        name: 'خالد العلي',
      ),
    ],
  );

  @override
  Future<Invite> inviteGuardian(String studentId, String accountId) => _answer(
    'inviteGuardian $studentId $accountId',
    () => inviteOf('G2N3W4CD'),
  );

  @override
  Future<TransferCode> transferCode(String studentId) =>
      _answer('transferCode $studentId', () => transferAnswer);

  @override
  Future<MosqueStudent> redeemTransfer(
    String mosqueId, {
    required String code,
    required String circleId,
  }) => _answer(
    'redeemTransfer $code $circleId',
    () => studentOf('s-moved', 'ياسر خالد', circleId: circleId),
  );
}

class FakeCircleFollowing implements CircleFollowing {
  final List<String> followed = [];

  @override
  Future<void> follow(String circleId) async => followed.add(circleId);
}

class FakeExternalLinks implements ExternalLinks {
  FakeExternalLinks({this.opens = true});

  final bool opens;
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return opens;
  }
}

/// Registers the manager's services for screens that look them up.
FakeManagerRepository registerManagerFakes({
  FakeManagerRepository? repository,
  FakeExternalLinks? links,
}) {
  final fake = repository ?? FakeManagerRepository();
  if (!sl.isRegistered<ManagerRepository>()) {
    sl
      ..registerSingleton<ManagerRepository>(fake)
      ..registerSingleton<CircleFollowing>(FakeCircleFollowing())
      ..registerSingleton<ExternalLinks>(links ?? FakeExternalLinks());
    addTearDown(sl.reset);
  }
  return fake;
}
