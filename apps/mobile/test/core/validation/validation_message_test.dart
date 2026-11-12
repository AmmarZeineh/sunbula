import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/validation/validation_failure.dart';
import 'package:sunbula/core/validation/validation_message.dart';

import '../../features/auth/auth_harness.dart';

void main() {
  test('every failure has an Arabic message', () {
    for (final failure in ValidationFailure.values) {
      expect(
        validationMessage(arabic, failure),
        isNotEmpty,
        reason: '$failure',
      );
    }
  });

  test('a rule the server shares uses the server words', () {
    expect(
      validationMessage(arabic, ValidationFailure.invalidPhone),
      arabic.error_INVALID_PHONE,
    );
    expect(
      validationMessage(arabic, ValidationFailure.passwordTooShort),
      arabic.error_PASSWORD_TOO_SHORT,
    );
  });
}
