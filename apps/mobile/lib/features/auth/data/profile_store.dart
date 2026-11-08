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
        },
        TeacherRole() => {
          'role': 'TEACHER',
          'circleId': role.circleId,
          'circleName': role.circleName,
          'mosqueId': role.mosqueId,
          'mosqueName': role.mosqueName,
        },
        GuardianRole() => {
          'role': 'GUARDIAN',
          'studentId': role.studentId,
          'studentName': role.studentName,
        },
      },
  ],
};

/// Throws on a malformed value.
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
        ),
        'TEACHER' => TeacherRole(
          circleId: role['circleId']! as String,
          circleName: role['circleName']! as String,
          mosqueId: role['mosqueId']! as String,
          mosqueName: role['mosqueName']! as String,
        ),
        'GUARDIAN' => GuardianRole(
          studentId: role['studentId']! as String,
          studentName: role['studentName']! as String,
        ),
        final other => throw FormatException('Unknown role $other'),
      },
  ],
);
