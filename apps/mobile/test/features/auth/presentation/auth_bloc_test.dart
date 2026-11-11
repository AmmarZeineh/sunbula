import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/router.dart';
import 'package:sunbula/features/auth/domain/auth_error.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/auth/presentation/auth_error_message.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';

import '../auth_harness.dart';

/// Sends [event] and waits until the bloc has settled on a state.
Future<AuthState> settle(AuthBloc bloc, [AuthEvent? event]) async {
  if (event != null) {
    bloc.add(event);
  }
  await pumpEventQueue();
  return bloc.state;
}

Future<AuthSignedIn> signedIn(AuthBloc bloc) async {
  final state = await settle(
    bloc,
    const SignInSubmitted(phone: '0944 123 456', password: 'secret-123'),
  );
  return state as AuthSignedIn;
}

void main() {
  test('sign in success routes to chooser when 2 roles', () async {
    final h = AuthHarness();
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());

    final state = await signedIn(bloc);

    expect(state.roles.entries, hasLength(2));
    expect(state.active, isNull);
    expect(authRedirect(state, AppRoutes.signIn), AppRoutes.chooseRole);
    expect(h.storedTokens, isNotNull);
    await bloc.close();
  });

  test('single role skips chooser', () async {
    final h = AuthHarness(server: FakeAuthServer(roles: [teacherRole]));
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());

    final state = await signedIn(bloc);

    expect(
      state.active,
      const RoleEntry(
        role: AppRole.teacher,
        scopeId: 'circle-1',
        title: 'حلقة الفجر',
        hint: 'الجلسة القادمة: اليوم',
      ),
    );
    expect(authRedirect(state, AppRoutes.signIn), AppRoutes.home);
    expect(authRedirect(state, AppRoutes.chooseRole), AppRoutes.home);
    await bloc.close();
  });

  test('chooser shown again on next launch', () async {
    final h = AuthHarness();
    final first = h.newBloc();
    await settle(first, const AuthStarted());
    final chosen = (await signedIn(first)).roles.entries.last;
    final afterChoice = await settle(first, RoleChosen(chosen));
    expect((afterChoice as AuthSignedIn).active, chosen);
    expect(authRedirect(afterChoice, AppRoutes.chooseRole), AppRoutes.home);
    await first.close();

    // The app opens again.
    final second = h.newBloc();
    final restored = await settle(second, const AuthStarted());

    expect(restored, isA<AuthSignedIn>());
    expect((restored as AuthSignedIn).active, isNull);
    expect(authRedirect(restored, AppRoutes.launch), AppRoutes.chooseRole);
    await second.close();
  });

  test('redeem with wrong code shows error_INVALID_INVITE', () async {
    final h = AuthHarness(
      server: FakeAuthServer(redeemError: 'INVALID_INVITE'),
    );
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());

    final state = await settle(
      bloc,
      const InviteSubmitted(
        phone: '0944 123 456',
        code: 'K7MQ2X9P',
        password: 'secret-123',
      ),
    );

    expect(state, isA<AuthSignedOut>());
    final error = (state as AuthSignedOut).errorFor(AuthForm.invite);
    expect(error, const AuthRefused('INVALID_INVITE'));
    expect(authErrorMessage(arabic, error!), arabic.error_INVALID_INVITE);
    expect(state.errorFor(AuthForm.signIn), isNull);
    expect(h.storedTokens, isNull);
    await bloc.close();
  });

  test('sign out with 3 unsent records is refused and tokens kept', () async {
    final h = AuthHarness(unsent: 3);
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());
    await signedIn(bloc);
    final tokens = h.storedTokens;

    final state = await settle(bloc, const SignOutRequested());

    expect(state, isA<AuthSignedIn>());
    expect((state as AuthSignedIn).signOutBlockedBy, 3);
    expect(h.storedTokens, tokens);
    expect(h.profiles.profile, isNotNull);
    expect(h.server.calls, isNot(contains('POST /api/v1/auth/logout')));
    expect(h.cleared, isEmpty);
    await bloc.close();
  });

  test('sign out with nothing unsent forgets the session and tells the '
      'server', () async {
    final h = AuthHarness();
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());
    await signedIn(bloc);

    final state = await settle(bloc, const SignOutRequested());

    expect(state, isA<AuthSignedOut>());
    expect(authRedirect(state, AppRoutes.home), AppRoutes.signIn);
    expect(h.storedTokens, isNull);
    expect(h.profiles.profile, isNull);
    expect(h.server.calls, contains('POST /api/v1/auth/logout'));
    // The account's offline cache goes with the session.
    expect(h.cleared, ['account-1']);
    await bloc.close();
  });

  test('a session ended by the server returns to sign-in', () async {
    final h = AuthHarness();
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());
    await signedIn(bloc);

    h.expiry.notify();
    final state = await settle(bloc);

    expect(state, isA<AuthSignedOut>());
    expect(h.profiles.profile, isNull);
    // Not a sign-out: the account's cache waits for it to sign in again.
    expect(h.cleared, isEmpty);
    await bloc.close();
  });

  test('switching role returns to the chooser', () async {
    final h = AuthHarness();
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());
    final entries = (await signedIn(bloc)).roles.entries;
    await settle(bloc, RoleChosen(entries.first));

    final state = await settle(bloc, const RoleSwitchRequested());

    expect((state as AuthSignedIn).active, isNull);
    expect(authRedirect(state, AppRoutes.home), AppRoutes.chooseRole);
    await bloc.close();
  });

  test(
    'no-role account keeps its session and goes to the no-role screen',
    () async {
      final h = AuthHarness(server: FakeAuthServer(roles: [adminRole]));
      final bloc = h.newBloc();
      await settle(bloc, const AuthStarted());

      final state = await settle(
        bloc,
        const SignInSubmitted(phone: '0944', password: 'secret-123'),
      );

      expect(state, isA<AuthSignedIn>());
      expect((state as AuthSignedIn).roles.entries, isEmpty);
      expect(authRedirect(state, AppRoutes.signIn), AppRoutes.noRole);
      expect(h.storedTokens, isNotNull);
      await bloc.close();
    },
  );

  test('a restored account whose roles are gone is not signed out', () async {
    final h = AuthHarness(server: FakeAuthServer(roles: [teacherRole]));
    final first = h.newBloc();
    await settle(first, const AuthStarted());
    await signedIn(first);
    await first.close();

    // The circle went to another teacher.
    h.server.roles = [];
    final second = h.newBloc();
    final state = await settle(second, const AuthStarted());

    // This launch opens on the saved profile, whose one role is in use, so
    // the fresh (empty) roles wait for the next launch. The session stays.
    expect(state, isA<AuthSignedIn>());
    await second.close();
    final third = h.newBloc();
    final next = await settle(third, const AuthStarted());
    expect((next as AuthSignedIn).roles.entries, isEmpty);
    expect(authRedirect(next, AppRoutes.home), AppRoutes.noRole);
    expect(h.storedTokens, isNotNull);
    await third.close();
  });

  test('no-role sign-out with unsent records is refused', () async {
    final h = AuthHarness(server: FakeAuthServer(roles: []), unsent: 2);
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());
    await settle(
      bloc,
      const SignInSubmitted(phone: '0944', password: 'secret-123'),
    );

    final state = await settle(bloc, const SignOutRequested());

    expect((state as AuthSignedIn).signOutBlockedBy, 2);
    expect(state.roles.entries, isEmpty);
    expect(h.storedTokens, isNotNull);
    expect(h.server.calls, isNot(contains('POST /api/v1/auth/logout')));
    await bloc.close();
  });

  test('roles refreshed at launch apply at once on the chooser', () async {
    final h = AuthHarness();
    final first = h.newBloc();
    await settle(first, const AuthStarted());
    await signedIn(first);
    await first.close();

    // A third role was added since the profile was saved.
    h.server.roles = [managerRole, teacherRole, guardianRole];
    final second = h.newBloc();
    final state = await settle(second, const AuthStarted());

    expect((state as AuthSignedIn).active, isNull);
    expect(state.roles.entries, hasLength(3));
    expect(h.profiles.profile!.roles, hasLength(3));
    await second.close();
  });

  test('roles refreshed at launch leave a role in use alone', () async {
    final h = AuthHarness(server: FakeAuthServer(roles: [teacherRole]));
    final first = h.newBloc();
    await settle(first, const AuthStarted());
    await signedIn(first);
    await first.close();

    h.server.roles = [managerRole, teacherRole];
    final second = h.newBloc();
    final state = await settle(second, const AuthStarted());

    expect((state as AuthSignedIn).roles.entries, hasLength(1));
    expect(state.active, isNotNull);
    // Saved for the next launch.
    expect(h.profiles.profile!.roles, hasLength(2));
    await second.close();
  });

  test('the role hints follow role-chooser.html', () async {
    final h = AuthHarness(
      server: FakeAuthServer(roles: [managerRole, teacherRole, guardianRole]),
    );
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());

    final state = await signedIn(bloc);

    expect(
      [for (final e in state.roles.entries) e.hint],
      ['٤ حلقات، ٥٢ طالبًا', 'الجلسة القادمة: اليوم', 'أحمد'],
    );
    await bloc.close();
  });

  test('opens offline on the saved profile', () async {
    final h = AuthHarness();
    final first = h.newBloc();
    await settle(first, const AuthStarted());
    await signedIn(first);
    await first.close();

    h.server.offline = true;
    final second = h.newBloc();
    final restored = await settle(second, const AuthStarted());

    expect(restored, isA<AuthSignedIn>());
    expect((restored as AuthSignedIn).roles.entries, hasLength(2));
    await second.close();
  });

  test('offline at launch, the chooser is marked stale; a refresh online '
      'clears it', () async {
    final h = AuthHarness();
    final first = h.newBloc();
    await settle(first, const AuthStarted());
    await signedIn(first);
    await first.close();

    h.server.offline = true;
    final second = h.newBloc();
    final restored = await settle(second, const AuthStarted());
    expect((restored as AuthSignedIn).profileStale, isTrue);

    // Still offline: still stale.
    var done = Completer<AuthError?>();
    var state = await settle(second, ProfileRefreshRequested(done: done));
    expect(await done.future, const AuthOffline());
    expect((state as AuthSignedIn).profileStale, isTrue);

    h.server.offline = false;
    h.server.roles = [managerRole, teacherRole, guardianRole];
    done = Completer<AuthError?>();
    state = await settle(second, ProfileRefreshRequested(done: done));
    expect(await done.future, isNull);
    expect((state as AuthSignedIn).profileStale, isFalse);
    expect(state.roles.entries, hasLength(3));
    await second.close();
  });

  test('choosing a role and coming back keeps the stale mark', () async {
    final h = AuthHarness();
    final first = h.newBloc();
    await settle(first, const AuthStarted());
    await signedIn(first);
    await first.close();
    h.server.offline = true;
    final second = h.newBloc();
    final restored = await settle(second, const AuthStarted()) as AuthSignedIn;

    await settle(second, RoleChosen(restored.roles.entries.first));
    final back = await settle(second, const RoleSwitchRequested());

    expect((back as AuthSignedIn).active, isNull);
    expect(back.profileStale, isTrue);
    await second.close();
  });

  test('each refused sign-out is counted once', () async {
    final h = AuthHarness(unsent: 2);
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());
    await signedIn(bloc);

    var state = await settle(bloc, const SignOutRequested());
    expect((state as AuthSignedIn).signOutRefusals, 1);
    state = await settle(bloc, const SignOutRequested());
    expect((state as AuthSignedIn).signOutRefusals, 2);
    expect(state.signOutBlockedBy, 2);
    await bloc.close();
  });

  test('opens on sign-in without a stored session', () async {
    final bloc = AuthHarness().newBloc();

    final state = await settle(bloc, const AuthStarted());

    expect(state, isA<AuthSignedOut>());
    expect(authRedirect(state, AppRoutes.launch), AppRoutes.signIn);
    await bloc.close();
  });

  test('a new name keeps the role in use', () async {
    final h = AuthHarness();
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());
    final entries = (await signedIn(bloc)).roles.entries;
    await settle(bloc, RoleChosen(entries.first));

    final done = Completer<AuthError?>();
    final state = await settle(
      bloc,
      NameChangeRequested('  خالد العلي ', done: done),
    );

    expect(await done.future, isNull);
    expect((state as AuthSignedIn).profile.fullName, 'خالد العلي');
    expect(state.active, entries.first);
    expect(h.server.bodies.last, {'fullName': 'خالد العلي'});
    await bloc.close();
  });

  test('a rename offline says why and keeps the name', () async {
    final h = AuthHarness();
    final bloc = h.newBloc();
    await settle(bloc, const AuthStarted());
    await signedIn(bloc);
    h.server.offline = true;

    final done = Completer<AuthError?>();
    final state = await settle(bloc, NameChangeRequested('سامر', done: done));

    expect(await done.future, const AuthOffline());
    expect((state as AuthSignedIn).profile.fullName, 'خالد');
    await bloc.close();
  });
}
