import 'dart:async';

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
      ManagerRole(
        mosqueId: 'mosque-1',
        mosqueName: 'مسجد النور',
        activeCircleCount: 4,
        activeStudentCount: 52,
      ),
      GuardianRole(
        studentId: 'student-1',
        studentName: 'أحمد',
        mosqueName: 'مسجد النور',
      ),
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

  test('a rate-limited sign-in is refused as too many tries', () async {
    final h = AuthHarness(
      server: FakeAuthServer(loginError: 'TOO_MANY_REQUESTS'),
    );
    h.server.loginStatus = 429;

    final outcome = await h.repository.signIn(
      phone: '0944',
      password: 'secret-123',
    );

    expect(
      (outcome as AuthFailed).error,
      const AuthRefused('TOO_MANY_REQUESTS'),
    );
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

  test('stale /me after sign-out and new sign-in does not overwrite the new '
      'profile', () async {
    final h = AuthHarness();
    await h.repository.signIn(phone: '0944', password: 'secret-123');

    // A's profile refresh is slow…
    h.server.holdNextMe = Completer<void>();
    final hold = h.server.holdNextMe!;
    final stale = h.repository.refreshProfile();
    await pumpEventQueue();
    // …A signs out and B signs in meanwhile.
    await h.repository.signOut();
    h.server.accountId = 'account-2';
    await h.repository.signIn(phone: '0955', password: 'secret-456');
    expect(h.profiles.profile!.accountId, 'account-2');

    hold.complete();
    final outcome = await stale;

    expect((outcome as AuthFailed).error, const AuthSessionChanged());
    expect(h.profiles.profile!.accountId, 'account-2');
  });

  test('a stale /me after sign-out does not bring the profile back', () async {
    final h = AuthHarness();
    await h.repository.signIn(phone: '0944', password: 'secret-123');
    h.server.holdNextMe = Completer<void>();
    final hold = h.server.holdNextMe!;
    final stale = h.repository.refreshProfile();
    await pumpEventQueue();

    await h.repository.signOut();
    hold.complete();
    await stale;

    expect(h.profiles.profile, isNull);
  });

  test('a /me in flight when the server ends the session does not save the '
      'ended profile', () async {
    final h = AuthHarness();
    final ended = h.repository.sessionEnded.listen((_) {});
    addTearDown(ended.cancel);
    await h.repository.signIn(phone: '0944', password: 'secret-123');
    h.server.holdNextMe = Completer<void>();
    final hold = h.server.holdNextMe!;
    final stale = h.repository.refreshProfile();
    await pumpEventQueue();

    h.expiry.notify();
    await pumpEventQueue();
    expect(h.profiles.profile, isNull);
    hold.complete();
    final outcome = await stale;

    expect((outcome as AuthFailed).error, const AuthSessionChanged());
    expect(h.profiles.profile, isNull);
  });

  group('account changes', () {
    test('renaming saves the profile the server answers with', () async {
      final h = AuthHarness();
      await h.repository.signIn(phone: '0944', password: 'secret-123');

      final outcome = await h.repository.rename('خالد العلي');

      expect((outcome as AuthSucceeded).profile.fullName, 'خالد العلي');
      expect(h.profiles.profile!.fullName, 'خالد العلي');
      expect(h.server.calls.last, 'PATCH /api/v1/me');
      expect(h.server.bodies.last, {'fullName': 'خالد العلي'});
    });

    test('a rename offline changes nothing', () async {
      final h = AuthHarness();
      await h.repository.signIn(phone: '0944', password: 'secret-123');
      h.server.offline = true;

      final outcome = await h.repository.rename('خالد العلي');

      expect((outcome as AuthFailed).error, const AuthOffline());
      expect(h.profiles.profile!.fullName, 'خالد');
    });

    test('a changed password signs in again with it, keeping the phone '
        'signed in', () async {
      final h = AuthHarness();
      await h.repository.signIn(phone: '0944', password: 'secret-123');

      final outcome = await h.repository.changePassword(
        current: 'secret-123',
        next: 'new-secret-9',
      );

      expect(outcome, isA<AuthSucceeded>());
      expect(h.server.calls.sublist(2), [
        'POST /api/v1/me/password',
        'POST /api/v1/auth/login',
      ]);
      expect(h.server.bodies[2], {
        'currentPassword': 'secret-123',
        'newPassword': 'new-secret-9',
      });
      expect(h.server.bodies[3], {
        'phone': '+963944123456',
        'password': 'new-secret-9',
      });
      expect(h.storedTokens!.accessToken, 'access-2');
    });

    test('a wrong current password is refused and keeps the session', () async {
      final h = AuthHarness();
      await h.repository.signIn(phone: '0944', password: 'secret-123');
      h.server.passwordError = 'INVALID_CREDENTIALS';
      var ended = 0;
      h.expiry.expired.listen((_) => ended++);

      final outcome = await h.repository.changePassword(
        current: 'wrong-pass',
        next: 'new-secret-9',
      );

      expect(
        (outcome as AuthFailed).error,
        const AuthRefused('INVALID_CREDENTIALS'),
      );
      expect(h.storedTokens!.accessToken, 'access-1');
      await pumpEventQueue();
      expect(ended, 0, reason: 'not a session that ended');
    });
  });
}
