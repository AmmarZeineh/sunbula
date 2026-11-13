import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/format/phone_format.dart';

/// [number] between U+2066 (left-to-right isolate) and U+2069 (pop).
String isolated(String number) => '\u2066$number\u2069';

void main() {
  test('a Syrian number is shown as people write it', () {
    expect(formatPhone('+963944123456'), isolated('0944 123 456'));
  });

  test('anything else is shown as stored', () {
    expect(formatPhone('+9715012345'), isolated('+9715012345'));
    expect(formatPhone('+96311234567'), isolated('011234567'));
  });

  test('every number is one left-to-right unit: isolate, number, pop', () {
    for (final stored in ['+963944123456', '+4915112345678', '']) {
      final shown = formatPhone(stored);
      expect(shown.codeUnits.first, 0x2066, reason: stored);
      expect(shown.codeUnits.last, 0x2069, reason: stored);
      expect(
        shown.substring(1, shown.length - 1),
        isNot(anyOf(contains('\u2066'), contains('\u2069'))),
      );
    }
  });
}
