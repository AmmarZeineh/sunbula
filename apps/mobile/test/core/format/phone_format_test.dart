import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/format/phone_format.dart';

void main() {
  test('a Syrian mobile number in the national form', () {
    expect(formatPhone('+963944123456'), '0944 123 456');
  });

  test('another country, or an odd length, is shown as it is', () {
    expect(formatPhone('+9715012345'), '+9715012345');
    expect(formatPhone('+96311234567'), '011234567');
  });
}
