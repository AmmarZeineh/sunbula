import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/config/api_base_url.dart';

void main() {
  test('a defined URL is used as given', () {
    expect(
      apiBaseUrl(defined: 'https://api.sunbula.app', release: true),
      'https://api.sunbula.app',
    );
  });

  test('debug builds fall back to the emulator host, origin only', () {
    expect(apiBaseUrl(defined: '', release: false), 'http://10.0.2.2:3000');
    // The generated client's paths start with /api/v1 themselves.
    expect(Uri.parse(debugApiBaseUrl).path, isEmpty);
  });

  test('a release build without one fails at once', () {
    expect(() => apiBaseUrl(defined: '', release: true), throwsStateError);
  });
}
