/// The platforms the backend registers push tokens for.
enum DevicePlatform {
  android('ANDROID'),
  ios('IOS');

  const DevicePlatform(this.wireName);

  final String wireName;
}

/// The phone's push service (Firebase Cloud Messaging).
abstract interface class PushMessaging {
  DevicePlatform get platform;

  /// Asks to show notifications; whether they may be shown.
  Future<bool> requestPermission();

  /// This install's push token, or null when there is none yet.
  Future<String?> token();

  /// A new token, whenever the service replaces this install's token.
  Stream<String> get tokenRefreshes;

  /// Revokes this install's token at the push service, so nothing sent to
  /// it arrives any more; a later [token] is a new one.
  Future<void> deleteToken();

  /// The data of the notification whose tap launched the app, once.
  Future<Map<String, Object?>?> launchData();

  /// The data of each notification tapped while the app runs.
  Stream<Map<String, Object?>> get tapped;
}

/// The backend's record of which installs get an account's notifications.
abstract interface class DeviceRegistry {
  /// `POST /me/devices`: [token] gets the signed-in account's notifications
  /// (a token another account had moves to this one).
  Future<void> register(String token, DevicePlatform platform);

  /// `DELETE /me/devices/{token}`.
  Future<void> unregister(String token);
}
