import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/auth/domain/auth_error.dart';
import 'package:sunbula/features/auth/domain/auth_outcome.dart';
import 'package:sunbula/features/auth/domain/profile.dart';

import '../auth_harness.dart';

void main() {
  test('signing in stores the pair and saves the profile from GET /me, '
      'leaving out the admin role', () async {
    final h = AuthHarness(
      server: FakeAuthServer(roles: [adminRole, managerRole, guardianRole]),
    );

    final outcome = await h.repository.signIn(
      phone: '0944',
      password: 'secret-123',
    );

    final profile = (outcome as AuthSucceeded).profile;
    expect(profile.accountId, 'account-1');
    expect(profile.fullName, 'خالد');
    expect(profile.roles, const [
      ManagerRole(mosqueId: 'mosque-1', mosqueName: 'مسجد النور'),
      GuardianRole(studentId: 'student-1', studentName: 'أحمد'),
    ]);
    expect(h.storedTokens!.accessToken, 'access-1');
    expect(h.profiles.profile, same(profile));
    expect(h.server.calls, ['POST /api/v1/auth/login', 'GET /api/v1/me']);
  });

  test('GET /me is sent with the new access token', () async {
    final h = AuthHarness();

    await h.repository.signIn(phone: '0944', password: 'secret-123');

    expect(h.server.authorizations.last, 'Bearer access-1');
  });

  test('a refused sign-in keeps nothing', () async {
    final h = AuthHarness(
      server: FakeAuthServer(redeemError: 'INVITE_EXPIRED'),
    );

    final outcome = await h.repository.redeemInvite(
      phone: '0944',
      code: 'K7MQ2X9P',
      password: 'secret-123',
    );

    expect((outcome as AuthFailed).error, const AuthRefused('INVITE_EXPIRED'));
    expect(h.storedTokens, isNull);
    expect(h.profiles.profile, isNull);
  });

  test('when the profile cannot be loaded after sign-in, the session is '
      'dropped', () async {
    final h = AuthHarness();
    h.server.offlineMe = true;

    final outcome = await h.repository.signIn(
      phone: '0944',
      password: 'secret-123',
    );

    expect((outcome as AuthFailed).error, const AuthOffline());
    expect(h.storedTokens, isNull);
  });

  test('signing out offline still forgets the session', () async {
    final h = AuthHarness();
    await h.repository.signIn(phone: '0944', password: 'secret-123');
    h.server.offline = true;

    await h.repository.signOut();
    await pumpEventQueue();

    expect(h.storedTokens, isNull);
    expect(h.profiles.profile, isNull);
    expect(await h.repository.hasSession(), isFalse);
  });

  test(
    'the logout call carries the refresh token of the ended session',
    () async {
      final h = AuthHarness();
      await h.repository.signIn(phone: '0944', password: 'secret-123');

      await h.repository.signOut();
      await pumpEventQueue();

      expect(h.server.bodies.last, {'refreshToken': 'refresh-1'});
    },
  );
}
