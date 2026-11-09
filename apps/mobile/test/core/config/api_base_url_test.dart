import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/config/api_base_url.dart';

void main() {
  test('a defined URL is used as given', () {
    expect(
      apiBaseUrl(
        defined: 'https://api.sunbula.app',
        release: true,
        platform: TargetPlatform.android,
      ),
      'https://api.sunbula.app',
    );
  });

  test('debug on Android falls back to the emulator host, origin only', () {
    expect(
      apiBaseUrl(defined: '', release: false, platform: TargetPlatform.android),
      'http://10.0.2.2:3000',
    );
    // The generated client's paths start with /api/v1 themselves.
    expect(Uri.parse(androidEmulatorApiBaseUrl).path, isEmpty);
  });

  test('debug on the iOS simulator (or desktop) falls back to localhost', () {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
      expect(
        apiBaseUrl(defined: '', release: false, platform: platform),
        'http://localhost:3000',
      );
    }
    expect(Uri.parse(localhostApiBaseUrl).path, isEmpty);
  });

  test('a release build without one fails at once', () {
    expect(
      () =>
          apiBaseUrl(defined: '', release: true, platform: TargetPlatform.iOS),
      throwsStateError,
    );
  });
}
