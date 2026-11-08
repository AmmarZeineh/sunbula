import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/app.dart';
import 'package:sunbula/core/design/widgets/mihrab_tab_bar.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/auth/presentation/sign_in_screen.dart';
import 'package:sunbula/features/roles/presentation/role_chooser_screen.dart';

import '../features/auth/auth_harness.dart';

Future<void> pumpApp(WidgetTester tester, AuthBloc bloc) async {
  await tester.pumpWidget(SunbulaApp(authBloc: bloc..add(const AuthStarted())));
  await tester.pumpAndSettle();
}

Future<void> signIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), '0944 123 456');
  await tester.enterText(find.byType(TextField).at(1), 'secret-123');
  await tester.tap(find.text('دخول'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens right-to-left in Arabic on sign-in when signed out', (
    tester,
  ) async {
    final bloc = AuthHarness().newBloc();
    addTearDown(bloc.close);

    await pumpApp(tester, bloc);

    final context = tester.element(find.byType(SignInScreen));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Localizations.localeOf(context), const Locale('ar'));
    expect(find.text('سنبلة'), findsOneWidget);
  });

  testWidgets('two roles: sign-in leads to the chooser, then the home', (
    tester,
  ) async {
    final bloc = AuthHarness().newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);

    await signIn(tester);
    expect(find.byType(RoleChooserScreen), findsOneWidget);

    await tester.tap(find.text('حلقة الفجر'));
    await tester.pumpAndSettle();

    final bar = tester.widget<MihrabTabBar>(find.byType(MihrabTabBar));
    expect([for (final t in bar.tabs) t.label], ['الطلاب', 'الحلقة', 'حسابي']);
    expect(bar.currentIndex, 1);
  });

  testWidgets('switching role from the account tab returns to the chooser', (
    tester,
  ) async {
    final bloc = AuthHarness().newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);
    await signIn(tester);
    await tester.tap(find.text('مسجد النور').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تبديل الدور'));
    await tester.pumpAndSettle();

    expect(find.byType(RoleChooserScreen), findsOneWidget);
  });

  testWidgets('signing out returns to sign-in', (tester) async {
    final h = AuthHarness(server: FakeAuthServer(roles: [teacherRole]));
    final bloc = h.newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);
    await signIn(tester);

    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();
    expect(find.text('تبديل الدور'), findsNothing);
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(h.storedTokens, isNull);
  });

  testWidgets('a session ended by the server returns to sign-in', (
    tester,
  ) async {
    final h = AuthHarness(server: FakeAuthServer(roles: [teacherRole]));
    final bloc = h.newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);
    await signIn(tester);
    expect(find.byType(MihrabTabBar), findsOneWidget);

    h.expiry.notify();
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('the invite link opens the invite and back returns', (
    tester,
  ) async {
    final bloc = AuthHarness().newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);

    await tester.tap(find.text('وصلني رمز دعوة'));
    await tester.pumpAndSettle();
    expect(find.text('رمز الدعوة'), findsOneWidget);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('redeeming an invite leads to the chooser', (tester) async {
    final bloc = AuthHarness().newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);
    await tester.tap(find.text('وصلني رمز دعوة'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), '0944 123 456');
    await tester.enterText(find.byType(TextField).at(1), 'K7MQ2X9P');
    await tester.pump();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'secret-123');
    await tester.enterText(find.byType(TextField).at(1), 'secret-123');
    await tester.tap(find.text('إنشاء الحساب والدخول'));
    await tester.pumpAndSettle();

    expect(find.byType(RoleChooserScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
  });
}
