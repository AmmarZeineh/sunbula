import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/auth/domain/auth_error.dart';
import 'package:sunbula/features/auth/domain/change_password.dart';

import '../auth_harness.dart';

void main() {
  Future<AuthHarness> signedIn() async {
    final h = AuthHarness();
    await h.repository.signIn(phone: '0944 123 456', password: 'secret-123');
    return h;
  }

  test('a changed password answers nothing', () async {
    final h = await signedIn();

    final error = await ChangePassword(h.repository)(
      current: 'secret-123',
      next: 'secret-456',
    );

    expect(error, isNull);
  });

  test('a wrong current password answers why', () async {
    final h = await signedIn();
    h.server.passwordError = 'INVALID_CREDENTIALS';

    final error = await ChangePassword(h.repository)(
      current: 'wrong-pass',
      next: 'secret-456',
    );

    expect(error, const AuthRefused('INVALID_CREDENTIALS'));
  });
}
