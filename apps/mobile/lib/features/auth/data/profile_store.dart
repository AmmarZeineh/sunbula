import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/profile.dart';

/// Keeps the signed-in [Profile] between launches, so the app opens without
/// a connection.
abstract interface class ProfileStore {
  /// The saved profile, or null.
  Future<Profile?> read();

  Future<void> write(Profile profile);

  Future<void> clear();
}

/// [ProfileStore] in the platform keystore, beside the tokens: the profile
/// holds names and a phone number.
final class SecureProfileStore implements ProfileStore {
  SecureProfileStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  static const String storageKey = 'sunbula.auth.profile';

  final FlutterSecureStorage _storage;

  @override
  Future<Profile?> read() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null) {
      return null;
    }
    try {
      return profileFromJson(jsonDecode(raw) as Map<String, Object?>);
    } on Object {
      // Unreadable (a format from another app version): load it again.
      return null;
    }
  }

  @override
  Future<void> write(Profile profile) => _storage.write(
    key: storageKey,
    value: jsonEncode(profileToJson(profile)),
  );

  @override
  Future<void> clear() => _storage.delete(key: storageKey);
}

Map<String, Object?> profileToJson(Profile p) => {
  'accountId': p.accountId,
  'phone': p.phone,
  'fullName': p.fullName,
  'roles': [
    for (final role in p.roles)
      switch (role) {
        ManagerRole() => {
          'role': 'MANAGER',
          'mosqueId': role.mosqueId,
          'mosqueName': role.mosqueName,
          'activeCircleCount': role.activeCircleCount,
          'activeStudentCount': role.activeStudentCount,
        },
        TeacherRole() => {
          'role': 'TEACHER',
          'circleId': role.circleId,
          'circleName': role.circleName,
          'mosqueId': role.mosqueId,
          'mosqueName': role.mosqueName,
          'scheduleDays': role.scheduleDays,
        },
        GuardianRole() => {
          'role': 'GUARDIAN',
          'studentId': role.studentId,
          'studentName': role.studentName,
          'mosqueName': role.mosqueName,
        },
      },
  ],
};

/// Throws on a malformed value. The role summaries (counts, class days, a
/// child's mosque) are missing from profiles saved by older versions of the
/// app; they read as unknown.
Profile profileFromJson(Map<String, Object?> json) => Profile(
  accountId: json['accountId']! as String,
  phone: json['phone']! as String,
  fullName: json['fullName'] as String?,
  roles: [
    for (final role in (json['roles']! as List).cast<Map<String, Object?>>())
      switch (role['role']) {
        'MANAGER' => ManagerRole(
          mosqueId: role['mosqueId']! as String,
          mosqueName: role['mosqueName']! as String,
          activeCircleCount: role['activeCircleCount'] as int?,
          activeStudentCount: role['activeStudentCount'] as int?,
        ),
        'TEACHER' => TeacherRole(
          circleId: role['circleId']! as String,
          circleName: role['circleName']! as String,
          mosqueId: role['mosqueId']! as String,
          mosqueName: role['mosqueName']! as String,
          scheduleDays: (role['scheduleDays'] as List?)?.cast<int>().toList(
            growable: false,
          ),
        ),
        'GUARDIAN' => GuardianRole(
          studentId: role['studentId']! as String,
          studentName: role['studentName']! as String,
          mosqueName: role['mosqueName'] as String?,
        ),
        final other => throw FormatException('Unknown role $other'),
      },
  ],
);
