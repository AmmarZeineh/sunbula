import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/auth/data/profile_store.dart';
import 'package:sunbula/features/auth/domain/profile.dart';

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  const profile = Profile(
    accountId: 'account-1',
    phone: '+963944123456',
    fullName: null,
    roles: [
      ManagerRole(
        mosqueId: 'm1',
        mosqueName: 'مسجد النور',
        activeCircleCount: 4,
        activeStudentCount: 52,
      ),
      TeacherRole(
        circleId: 'c1',
        circleName: 'حلقة الفجر',
        mosqueId: 'm1',
        mosqueName: 'مسجد النور',
        scheduleDays: [0, 2, 4],
      ),
      GuardianRole(
        studentId: 's1',
        studentName: 'أحمد',
        mosqueName: 'مسجد النور',
      ),
      GuardianRole(studentId: 's2', studentName: 'سارة'),
    ],
  );

  test('reads back what it wrote, across instances', () async {
    await SecureProfileStore().write(profile);

    final read = await SecureProfileStore().read();

    expect(read!.accountId, profile.accountId);
    expect(read.phone, profile.phone);
    expect(read.fullName, isNull);
    expect(read.roles, profile.roles);
  });

  test('a child without a mosque name reads back without one', () async {
    await SecureProfileStore().write(profile);

    final read = await SecureProfileStore().read();

    expect((read!.roles[2] as GuardianRole).mosqueName, 'مسجد النور');
    expect((read.roles[3] as GuardianRole).mosqueName, isNull);
  });

  test('a stored guardian saved before the mosque name was kept reads it '
      'as unknown', () async {
    FlutterSecureStorage.setMockInitialValues({
      SecureProfileStore.storageKey: jsonEncode({
        'accountId': 'account-1',
        'phone': '+963944123456',
        'fullName': null,
        'roles': [
          {'role': 'GUARDIAN', 'studentId': 's1', 'studentName': 'أحمد'},
        ],
      }),
    });

    final read = await SecureProfileStore().read();

    expect(read!.roles, const [
      GuardianRole(studentId: 's1', studentName: 'أحمد'),
    ]);
  });

  test('clear forgets it', () async {
    final store = SecureProfileStore();
    await store.write(profile);
    await store.clear();

    expect(await store.read(), isNull);
  });

  test('an unreadable value reads as nothing saved', () async {
    FlutterSecureStorage.setMockInitialValues({
      SecureProfileStore.storageKey: '{"accountId": 1}',
    });

    expect(await SecureProfileStore().read(), isNull);
  });

  test('a profile saved by the previous build (no role summaries) still '
      'loads, with the summaries unknown', () async {
    FlutterSecureStorage.setMockInitialValues({
      SecureProfileStore.storageKey: jsonEncode({
        'accountId': 'account-1',
        'phone': '+963944123456',
        'fullName': 'خالد',
        'roles': [
          {'role': 'MANAGER', 'mosqueId': 'm1', 'mosqueName': 'مسجد النور'},
          {
            'role': 'TEACHER',
            'circleId': 'c1',
            'circleName': 'حلقة الفجر',
            'mosqueId': 'm1',
            'mosqueName': 'مسجد النور',
          },
        ],
      }),
    });

    final read = await SecureProfileStore().read();

    expect(read!.roles, const [
      ManagerRole(mosqueId: 'm1', mosqueName: 'مسجد النور'),
      TeacherRole(
        circleId: 'c1',
        circleName: 'حلقة الفجر',
        mosqueId: 'm1',
        mosqueName: 'مسجد النور',
      ),
    ]);
    final manager = read.roles.first as ManagerRole;
    expect(manager.activeCircleCount, isNull);
    expect((read.roles.last as TeacherRole).scheduleDays, isNull);
  });
}
