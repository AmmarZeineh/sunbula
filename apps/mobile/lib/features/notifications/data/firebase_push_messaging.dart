import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../domain/push_ports.dart';

/// [PushMessaging] on Firebase Cloud Messaging. Needs `Firebase.initializeApp`
/// first.
///
/// It uses FCM registration tokens, which firebase_messaging 17 marks
/// deprecated in favour of installation IDs for "direct send". The backend
/// sends to registration tokens (`POST /me/devices` takes one), so the token
/// API stays until the backend moves; the deprecations are ignored here
/// only.
class FirebasePushMessaging implements PushMessaging {
  FirebasePushMessaging([FirebaseMessaging? messaging])
    : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  @override
  DevicePlatform get platform =>
      Platform.isIOS ? DevicePlatform.ios : DevicePlatform.android;

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission();
    return switch (settings.authorizationStatus) {
      AuthorizationStatus.authorized || AuthorizationStatus.provisional => true,
      _ => false,
    };
  }

  @override
  // ignore: deprecated_member_use
  Future<String?> token() => _messaging.getToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenRefreshes => _messaging.onTokenRefresh;

  @override
  // ignore: deprecated_member_use
  Future<void> deleteToken() => _messaging.deleteToken();

  @override
  Future<Map<String, Object?>?> launchData() async =>
      (await _messaging.getInitialMessage())?.data;

  @override
  Stream<Map<String, Object?>> get tapped =>
      FirebaseMessaging.onMessageOpenedApp.map((message) => message.data);
}
