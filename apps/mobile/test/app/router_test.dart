import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/router.dart';
import 'package:sunbula/features/auth/domain/auth_error.dart';
import 'package:sunbula/features/auth/domain/profile.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';
import 'package:sunbula/features/roles/presentation/l10n_role_copy.dart';

import '../features/auth/auth_harness.dart';

AuthSignedIn signedInWith(List<AccountRole> roles, {bool chosen = false}) {
  final set = RoleSet.of(
    Profile(accountId: 'a', phone: 'p', fullName: null, roles: roles),
    L10nRoleCopy(arabic),
  );
  return AuthSignedIn(
    profile: Profile(accountId: 'a', phone: 'p', fullName: null, roles: roles),
    roles: set,
    active: chosen ? set.entries.first : set.single,
  );
}

const manager = ManagerRole(mosqueId: 'm', mosqueName: 'مسجد النور');
const teacher = TeacherRole(
  circleId: 'c',
  circleName: 'حلقة الفجر',
  mosqueId: 'm',
  mosqueName: 'مسجد النور',
);

void main() {
  const all = [
    AppRoutes.launch,
    AppRoutes.signIn,
    AppRoutes.invite,
    AppRoutes.chooseRole,
    AppRoutes.home,
  ];

  test('while restoring, everything waits on the launch screen', () {
    for (final location in all) {
      expect(
        authRedirect(const AuthRestoring(), location),
        location == AppRoutes.launch ? null : AppRoutes.launch,
      );
    }
  });

  test('signed out, only sign-in and the invite are open', () {
    const state = AuthSignedOut(
      failure: (form: AuthForm.signIn, error: AuthOffline()),
    );
    expect(authRedirect(state, AppRoutes.signIn), isNull);
    expect(authRedirect(state, AppRoutes.invite), isNull);
    expect(authRedirect(state, AppRoutes.launch), AppRoutes.signIn);
    expect(authRedirect(state, AppRoutes.chooseRole), AppRoutes.signIn);
    expect(authRedirect(state, AppRoutes.home), AppRoutes.signIn);
  });

  test('more than one role and none chosen: the chooser', () {
    final state = signedInWith([manager, teacher]);
    for (final location in all) {
      expect(
        authRedirect(state, location),
        location == AppRoutes.chooseRole ? null : AppRoutes.chooseRole,
      );
    }
  });

  test('a role in use: its home, and deeper home routes stay', () {
    for (final state in [
      signedInWith([teacher]),
      signedInWith([manager, teacher], chosen: true),
    ]) {
      expect(authRedirect(state, AppRoutes.launch), AppRoutes.home);
      expect(authRedirect(state, AppRoutes.signIn), AppRoutes.home);
      expect(authRedirect(state, AppRoutes.invite), AppRoutes.home);
      expect(authRedirect(state, AppRoutes.chooseRole), AppRoutes.home);
      expect(authRedirect(state, AppRoutes.home), isNull);
      expect(authRedirect(state, '${AppRoutes.home}/student/1'), isNull);
    }
  });
}
