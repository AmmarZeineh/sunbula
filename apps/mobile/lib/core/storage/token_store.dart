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

  /// Writes [next] (or, when null, clears) only while the stored pair is
  /// still [expected], and says whether it did. A refresh ends through here,
  /// so one that finishes after sign-out, or after another account signed in,
  /// can neither bring the old session back nor end the new one.
  Future<bool> replace(AuthTokens expected, AuthTokens? next);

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

  /// The tail of the operations queued so far. Each one starts after the one
  /// before it ends, so a [replace] reads and writes with nothing in between.
  Future<void> _last = Future.value();

  Future<T> _serially<T>(Future<T> Function() operation) {
    final result = _last.then((_) => operation());
    _last = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  @override
  Future<AuthTokens?> read() => _serially(_read);

  @override
  Future<void> write(AuthTokens t) => _serially(() => _write(t));

  @override
  Future<bool> replace(AuthTokens expected, AuthTokens? next) =>
      _serially(() async {
        if (await _read() != expected) {
          return false;
        }
        if (next == null) {
          await _delete();
        } else {
          await _write(next);
        }
        return true;
      });

  @override
  Future<void> clear() => _serially(_delete);

  Future<AuthTokens?> _read() async {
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

  Future<void> _delete() => _storage.delete(key: storageKey);

  Future<void> _write(AuthTokens t) => _storage.write(
    key: storageKey,
    value: jsonEncode({
      'accessToken': t.accessToken,
      'refreshToken': t.refreshToken,
    }),
  );
}
