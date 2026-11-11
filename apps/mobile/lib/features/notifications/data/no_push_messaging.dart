import '../domain/push_ports.dart';

/// [PushMessaging] when the push service could not start: no token, so
/// nothing is registered, and no notifications are tapped. The app works
/// on without them.
class NoPushMessaging implements PushMessaging {
  const NoPushMessaging(this.platform);

  @override
  final DevicePlatform platform;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();

  @override
  Future<void> deleteToken() async {}

  @override
  Future<Map<String, Object?>?> launchData() async => null;

  @override
  Stream<Map<String, Object?>> get tapped => const Stream.empty();
}
