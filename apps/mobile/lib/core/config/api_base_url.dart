import 'package:flutter/foundation.dart';

/// The API's origin, from `--dart-define=API_BASE_URL=https://…`. The
/// generated client's paths already start with `/api/v1`, so this is the
/// origin only, without a path.
const String _defined = String.fromEnvironment('API_BASE_URL');

/// The local API as an Android emulator reaches it (the host's port 3000).
const String androidEmulatorApiBaseUrl = 'http://10.0.2.2:3000';

/// The local API from the iOS simulator or a desktop build, which share the
/// host's network. Plain http to an unqualified host is allowed by iOS App
/// Transport Security without an exception.
const String localhostApiBaseUrl = 'http://localhost:3000';

/// The API origin this build talks to. Debug and profile builds fall back to
/// the local API as [platform] (the running one by default) reaches it; a
/// release build must be given one.
String apiBaseUrl({
  String defined = _defined,
  bool release = kReleaseMode,
  TargetPlatform? platform,
}) {
  if (defined.isNotEmpty) {
    return defined;
  }
  if (release) {
    throw StateError(
      'API_BASE_URL is not set: build with --dart-define=API_BASE_URL=…',
    );
  }
  return (platform ?? defaultTargetPlatform) == TargetPlatform.android
      ? androidEmulatorApiBaseUrl
      : localhostApiBaseUrl;
}
