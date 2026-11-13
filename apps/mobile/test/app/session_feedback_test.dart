import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/app.dart';
import 'package:sunbula/core/design/feedback/arch_veil_view.dart';
import 'package:sunbula/core/design/feedback/sunbula_snackbar.dart';
import 'package:sunbula/core/design/motion/sunbula_motion.dart';
import 'package:sunbula/core/design/widgets/mihrab_tab_bar.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/auth/presentation/sign_in_screen.dart';
import 'package:sunbula/features/roles/presentation/no_role_screen.dart';
import 'package:sunbula/features/roles/presentation/role_chooser_screen.dart';

import '../features/account/account_fakes.dart';
import '../features/auth/auth_harness.dart';
import '../features/class_session/presentation/class_session_fakes.dart';
import '../features/manager/manager_fakes.dart';

/// What the person sees while the session changes: the veil while a
/// sign-out runs, and pages that move from one place of the app to the next
/// instead of snapping.

Future<void> _open(WidgetTester tester, AuthHarness h) async {
  final bloc = h.newBloc();
  addTearDown(bloc.close);
  await tester.pumpWidget(SunbulaApp(authBloc: bloc..add(const AuthStarted())));
  await tester.pumpAndSettle();
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), '0944 123 456');
  await tester.enterText(find.byType(TextField).at(1), 'secret-123');
  await tester.tap(find.text('دخول'));
  await tester.pumpAndSettle();
}

/// Taps [label] in the tab bar.
Future<void> _tab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(MihrabTabBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// The opacity [finder]'s page is drawn with: under 1 while it fades in.
double _pageOpacity(WidgetTester tester, Finder finder) {
  var opacity = 1.0;
  for (final fade in tester.widgetList<FadeTransition>(
    find.ancestor(of: finder, matching: find.byType(FadeTransition)),
  )) {
    opacity *= fade.opacity.value;
  }
  return opacity;
}

/// Half-way through a page transition, [arriving] is on its way in, above
/// what it replaces ([leaving]), which is still there.
Future<void> _expectMoving(
  WidgetTester tester, {
  required Finder arriving,
  required Finder leaving,
}) async {
  // Until the page is on its way: a sign-in first waits for the server.
  for (var i = 0; i < 20 && arriving.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.pump(SunbulaMotion.slow ~/ 2);
  expect(arriving, findsOneWidget);
  expect(leaving, findsWidgets);
  expect(_pageOpacity(tester, arriving), inExclusiveRange(0, 1));
  await tester.pumpAndSettle();
  expect(leaving, findsNothing);
}

void main() {
  setUp(() {
    registerClassSessionFakes();
    registerAccountFakes();
    registerManagerFakes();
  });

  group('signing out from the account tab', () {
    testWidgets('shows the veil while it runs, then goes to sign-in, where '
        'the veil has lifted', (tester) async {
      final h = AuthHarness(server: FakeAuthServer(roles: [teacherRole]));
      await _open(tester, h);
      await _signIn(tester);
      await _tab(tester, 'حسابي');

      final hold = h.holdSignOut = Completer<void>();
      await tester.tap(find.text('تسجيل الخروج'));
      await tester.pump();
      await tester.pump(SunbulaMotion.base);
      expect(find.byType(ArchVeilView), findsOneWidget);
      expect(find.text('جارٍ تسجيل الخروج'), findsOneWidget);
      // Under the veil, a second press does nothing.
      await tester.tap(find.text('تسجيل الخروج'), warnIfMissed: false);

      hold.complete();
      await tester.pumpAndSettle();
      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.byType(ArchVeilView), findsNothing);
      expect(h.storedTokens, isNull);
    });

    testWidgets('refused because records are unsent: the veil lifts and the '
        'snackbar says why', (tester) async {
      final h = AuthHarness(server: FakeAuthServer(roles: [teacherRole]));
      await _open(tester, h);
      await _signIn(tester);
      await _tab(tester, 'حسابي');

      // Recorded since the account tab last counted them.
      h.unsent = 2;
      final hold = h.holdSignOut = Completer<void>();
      await tester.tap(find.text('تسجيل الخروج'));
      await tester.pump();
      await tester.pump(SunbulaMotion.base);
      expect(find.byType(ArchVeilView), findsOneWidget);

      hold.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ArchVeilView), findsNothing);
      expect(find.byType(MihrabTabBar), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SunbulaSnackbar),
          matching: find.text('بعد إرسال السجلات'),
        ),
        findsOneWidget,
      );
      expect(h.storedTokens, isNotNull);
      await tester.pump(SunbulaSnackbar.duration);
      await tester.pumpAndSettle();
    });
  });

  group('signing out from the no-role screen', () {
    testWidgets('shows the veil, and lifts it when refused', (tester) async {
      final h = AuthHarness(
        server: FakeAuthServer(roles: [adminRole]),
        unsent: 1,
      );
      await _open(tester, h);
      await _signIn(tester);
      expect(find.byType(NoRoleScreen), findsOneWidget);

      final hold = h.holdSignOut = Completer<void>();
      await tester.tap(find.text('تسجيل الخروج'));
      await tester.pump();
      await tester.pump(SunbulaMotion.base);
      expect(find.text('جارٍ تسجيل الخروج'), findsOneWidget);
      hold.complete();
      await tester.pumpAndSettle();

      expect(find.byType(ArchVeilView), findsNothing);
      expect(find.byType(NoRoleScreen), findsOneWidget);
      expect(find.byType(SunbulaSnackbar), findsOneWidget);
      await tester.pump(SunbulaSnackbar.duration);
      await tester.pumpAndSettle();
    });

    testWidgets('shows the veil, then goes to sign-in', (tester) async {
      final h = AuthHarness(server: FakeAuthServer(roles: [adminRole]));
      await _open(tester, h);
      await _signIn(tester);

      final hold = h.holdSignOut = Completer<void>();
      await tester.tap(find.text('تسجيل الخروج'));
      await tester.pump();
      await tester.pump(SunbulaMotion.base);
      expect(find.text('جارٍ تسجيل الخروج'), findsOneWidget);
      hold.complete();
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.byType(ArchVeilView), findsNothing);
    });
  });

  group('the session moving the app to another place', () {
    testWidgets('signed in with two roles: sign-in gives way to the chooser', (
      tester,
    ) async {
      await _open(tester, AuthHarness());
      await tester.enterText(find.byType(TextField).at(0), '0944 123 456');
      await tester.enterText(find.byType(TextField).at(1), 'secret-123');
      await tester.tap(find.text('دخول'));

      await _expectMoving(
        tester,
        arriving: find.byType(RoleChooserScreen),
        leaving: find.byType(SignInScreen),
      );
    });

    testWidgets('choosing a role: the chooser gives way to the home', (
      tester,
    ) async {
      await _open(tester, AuthHarness());
      await _signIn(tester);

      await tester.tap(find.text('حلقة الفجر'));
      await _expectMoving(
        tester,
        arriving: find.byType(MihrabTabBar),
        leaving: find.byType(RoleChooserScreen),
      );
    });

    testWidgets('switching role: the home gives way to the chooser', (
      tester,
    ) async {
      await _open(tester, AuthHarness());
      await _signIn(tester);
      await tester.tap(find.text('حلقة الفجر'));
      await tester.pumpAndSettle();
      await _tab(tester, 'حسابي');

      await tester.tap(find.text('تبديل الدور'));
      await _expectMoving(
        tester,
        arriving: find.byType(RoleChooserScreen),
        leaving: find.byType(MihrabTabBar),
      );
    });

    testWidgets('signed out: the home gives way to sign-in', (tester) async {
      final h = AuthHarness(server: FakeAuthServer(roles: [teacherRole]));
      await _open(tester, h);
      await _signIn(tester);
      await _tab(tester, 'حسابي');

      await tester.tap(find.text('تسجيل الخروج'));
      await _expectMoving(
        tester,
        arriving: find.byType(SignInScreen),
        leaving: find.byType(MihrabTabBar),
      );
    });
  });
}
