import 'dart:math';

import 'package:dio/dio.dart';

/// The platform admin `tool/run_journey.sh` creates in the local stack.
const String adminPhone = String.fromEnvironment('JOURNEY_ADMIN_PHONE');
const String adminPassword = String.fromEnvironment('JOURNEY_ADMIN_PASSWORD');

/// What the journey works with: a mosque whose manager also teaches its one
/// circle (so they hold two roles), three students, and one guardian of all
/// three who has set a password.
final class JourneyWorld {
  const JourneyWorld({
    required this.circleId,
    required this.circleName,
    required this.teacherPhone,
    required this.guardianPhone,
    required this.password,
    required this.students,
  });

  final String circleId;
  final String circleName;

  /// The manager and teacher, local format as typed into the app.
  final String teacherPhone;
  final String guardianPhone;

  /// Every account's password.
  final String password;

  /// Student id → name, in the order they were added.
  final Map<String, String> students;
}

/// Builds a fresh [JourneyWorld] through the real API as its admin, manager
/// and guardian would: new phone numbers each run, so runs never collide.
Future<JourneyWorld> seedJourney(String baseUrl) async {
  if (adminPhone.isEmpty || adminPassword.isEmpty) {
    throw StateError(
      'Run the journey with tool/run_journey.sh: it creates the admin '
      'and passes JOURNEY_ADMIN_PHONE and JOURNEY_ADMIN_PASSWORD.',
    );
  }
  final api = Dio(
    BaseOptions(
      baseUrl: '$baseUrl/api/v1',
      contentType: Headers.jsonContentType,
    ),
  );
  final random = Random();
  String newPhone() => '093${1000000 + random.nextInt(8999999)}';
  final run = random.nextInt(9000) + 1000;
  const password = 'journey-pass-1';
  final teacherPhone = newPhone();
  final guardianPhone = newPhone();

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, Object> body, {
    String? token,
  }) async {
    final response = await api.post<Map<String, dynamic>>(
      path,
      data: body,
      options: Options(
        headers: {if (token != null) 'Authorization': 'Bearer $token'},
      ),
    );
    return response.data!;
  }

  Future<String> redeem(String phone, Map<String, dynamic> invite) async =>
      (await post('/auth/redeem', {
            'phone': phone,
            'code': invite['code'] as String,
            'password': password,
          }))['accessToken']
          as String;

  final admin =
      (await post('/auth/login', {
            'phone': adminPhone,
            'password': adminPassword,
          }))['accessToken']
          as String;

  final mosque = await post('/admin/mosques', {
    'name': 'مسجد الرحلة $run',
    'managerPhone': teacherPhone,
    'managerName': 'أحمد سعيد',
  }, token: admin);
  final manager = await redeem(
    teacherPhone,
    mosque['invite'] as Map<String, dynamic>,
  );
  final mosqueId = (mosque['mosque'] as Map<String, dynamic>)['id'] as String;

  // Every weekday, so the class is held whatever day the journey runs.
  final circleName = 'حلقة الفجر $run';
  final circle = await post('/mosques/$mosqueId/circles', {
    'name': circleName,
    'teacherPhone': teacherPhone,
    'teacherName': 'أحمد سعيد',
    'scheduleDays': [0, 1, 2, 3, 4, 5, 6],
  }, token: manager);
  final circleId = (circle['circle'] as Map<String, dynamic>)['id'] as String;

  final students = <String, String>{};
  for (final name in ['عمر يوسف', 'زيد محمد', 'مصطفى علي']) {
    final created = await post('/circles/$circleId/students', {
      'fullName': name,
      'gender': 'MALE',
      'guardians': [
        {'phone': guardianPhone, 'name': 'يوسف الخطيب'},
      ],
    }, token: manager);
    students[(created['student'] as Map<String, dynamic>)['id'] as String] =
        name;
    // The first student's invite: the guardian sets a password, so the
    // next two add the student to the account without a code.
    if (students.length == 1) {
      final invites = created['invites'] as List<dynamic>;
      await redeem(
        guardianPhone,
        (invites.single as Map<String, dynamic>)['invite']
            as Map<String, dynamic>,
      );
    }
  }

  return JourneyWorld(
    circleId: circleId,
    circleName: circleName,
    teacherPhone: teacherPhone,
    guardianPhone: guardianPhone,
    password: password,
    students: students,
  );
}
