import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The signed-in account's token pair: a 15-minute access JWT and the refresh
/// token it rotates with.
final class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  @override
  bool operator ==(Object other) =>
      other is AuthTokens &&
      other.accessToken == accessToken &&
      other.refreshToken == refreshToken;

  @override
  int get hashCode => Object.hash(accessToken, refreshToken);

  @override
  String toString() => 'AuthTokens(<redacted>)';
}

/// Where the token pair lives between launches.
abstract interface class TokenStore {
  /// The stored pair, or null when signed out.
  Future<AuthTokens?> read();

  /// Replaces the stored pair.
  Future<void> write(AuthTokens t);

  Future<void> clear();
}

/// [TokenStore] in the platform keystore (iOS Keychain, Android Keystore).
///
/// The pair is one value under one key, so a write can never leave a new
/// access token beside an old refresh token: the server revokes the whole
/// session when a used refresh token comes back.
final class SecureTokenStore implements TokenStore {
  SecureTokenStore([FlutterSecureStorage? storage])
    : _storage =
          storage ??
          const FlutterSecureStorage(
            // Readable by background sync once the phone was unlocked after
            // boot; never restored onto another device from a backup.
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  static const String storageKey = 'sunbula.auth.tokens';

  final FlutterSecureStorage _storage;

  @override
  Future<AuthTokens?> read() async {
    final raw = await _storage.read(key: storageKey);
    if (raw == null) {
      return null;
    }
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      return AuthTokens(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
      );
    } on Object {
      // Unreadable (a format from another app version): treat as signed out.
      return null;
    }
  }

  @override
  Future<void> write(AuthTokens t) => _storage.write(
    key: storageKey,
    value: jsonEncode({
      'accessToken': t.accessToken,
      'refreshToken': t.refreshToken,
    }),
  );

  @override
  Future<void> clear() => _storage.delete(key: storageKey);
}
