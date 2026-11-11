import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/app.dart';
import 'package:sunbula/core/design/feedback/stale_data_banner.dart';
import 'package:sunbula/core/design/feedback/sunbula_snackbar.dart';
import 'package:sunbula/core/design/widgets/mihrab_tab_bar.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/auth/presentation/sign_in_screen.dart';
import 'package:sunbula/features/roles/presentation/no_role_screen.dart';
import 'package:sunbula/features/roles/presentation/role_chooser_screen.dart';

import '../features/account/account_fakes.dart';
import '../features/auth/auth_harness.dart';
import '../features/class_session/presentation/class_session_fakes.dart';
import '../features/manager/manager_fakes.dart';
import '../features/student_record/presentation/student_record_fakes.dart';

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

/// Signs in on a first bloc that is then closed: the stores keep the
/// session, as when the app is killed and opened again.
Future<void> signInOutsideTheApp(WidgetTester tester, AuthHarness h) =>
    tester.runAsync(() async {
      final first = h.newBloc()..add(const AuthStarted());
      await pumpEventQueue();
      first.add(
        const SignInSubmitted(phone: '0944 123 456', password: 'secret-123'),
      );
      await pumpEventQueue();
      await first.close();
    });

void main() {
  // The teacher's home is the class screen, which looks its services up.
  setUp(() {
    registerClassSessionFakes();
    registerAccountFakes();
    registerManagerFakes();
  });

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

  testWidgets('no-role account sees the no-role screen', (tester) async {
    final h = AuthHarness(
      server: FakeAuthServer(roles: [adminRole]),
      unsent: 1,
    );
    final bloc = h.newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);

    await signIn(tester);

    expect(find.byType(NoRoleScreen), findsOneWidget);
    expect(find.text(arabic.noRoleTitle), findsOneWidget);
    expect(find.text(arabic.noRoleBody), findsOneWidget);

    // Records wait on the phone: signing out is refused, with the reason.
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    expect(find.byType(NoRoleScreen), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NoRoleScreen),
        matching: find.text('بعد إرسال السجلات'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(SunbulaSnackbar),
        matching: find.text('بعد إرسال السجلات'),
      ),
      findsOneWidget,
    );
    expect(h.storedTokens, isNotNull);

    // Once they are sent, signing out works.
    h.unsent = 0;
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(h.storedTokens, isNull);
  });

  testWidgets('a cold start with a stored session skips sign-in', (
    tester,
  ) async {
    final h = AuthHarness();
    await signInOutsideTheApp(tester, h);

    // The app opens again on the stored session: two roles, the chooser.
    final bloc = h.newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);

    expect(find.byType(RoleChooserScreen), findsOneWidget);
    expect(find.byType(SignInScreen), findsNothing);
    expect(find.text('٤ حلقات، ٥٢ طالبًا'), findsOneWidget);
    expect(find.text('الجلسة القادمة: اليوم'), findsOneWidget);
  });

  testWidgets('a cold start with one stored role opens its home', (
    tester,
  ) async {
    registerStudentRecordFakes(
      FakeStudentRecordRepository()
        ..records['student-1'] = omarRecord(id: 'student-1', name: 'أحمد'),
      mushaf: FakeMushaf(),
    );
    final h = AuthHarness(server: FakeAuthServer(roles: [guardianRole]));
    await signInOutsideTheApp(tester, h);

    final bloc = h.newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);

    final bar = tester.widget<MihrabTabBar>(find.byType(MihrabTabBar));
    expect(
      [for (final t in bar.tabs) t.label],
      ['التسميعات', 'أبنائي', 'حسابي'],
    );
    expect(find.byType(SignInScreen), findsNothing);
  });

  testWidgets('a refused sign-out drops the snackbar each time', (
    tester,
  ) async {
    final h = AuthHarness(
      server: FakeAuthServer(roles: [teacherRole]),
      unsent: 3,
    );
    final bloc = h.newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);
    await signIn(tester);
    await tester.tap(find.text('حسابي'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(SunbulaSnackbar),
        matching: find.text('بعد إرسال السجلات'),
      ),
      findsOneWidget,
    );
    await tester.pump(SunbulaSnackbar.duration);
    await tester.pumpAndSettle();
    expect(find.byType(SunbulaSnackbar), findsNothing);

    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();
    expect(find.byType(SunbulaSnackbar), findsOneWidget);
    expect(h.storedTokens, isNotNull);
    await tester.pump(SunbulaSnackbar.duration);
    await tester.pumpAndSettle();
  });

  testWidgets('offline at launch, the chooser keeps the saved roles under a '
      'stale card, and تحديث loads them again', (tester) async {
    final h = AuthHarness();
    await signInOutsideTheApp(tester, h);
    h.server.offline = true;

    final bloc = h.newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);

    expect(find.byType(RoleChooserScreen), findsOneWidget);
    expect(find.byType(StaleDataBanner), findsOneWidget);
    expect(find.text('تعرض آخر بيانات محفوظة'), findsOneWidget);

    // Still offline: the card stays, and the snackbar says so.
    await tester.tap(find.text('تحديث'));
    await tester.pumpAndSettle();
    expect(find.byType(StaleDataBanner), findsOneWidget);
    expect(find.byType(SunbulaSnackbar), findsOneWidget);
    await tester.pump(SunbulaSnackbar.duration);
    await tester.pumpAndSettle();

    // Online, but the server fails: the snackbar says so, not "no
    // connection".
    h.server.offline = false;
    h.server.meError = 'INTERNAL_ERROR';
    await tester.tap(find.text('تحديث'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(SunbulaSnackbar),
        matching: find.text(arabic.error_INTERNAL_ERROR),
      ),
      findsOneWidget,
    );
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
    await tester.pump(SunbulaSnackbar.duration);
    await tester.pumpAndSettle();

    h.server.meError = null;
    await tester.tap(find.text('تحديث'));
    await tester.pumpAndSettle();
    expect(find.byType(StaleDataBanner), findsNothing);
    expect(find.byType(SunbulaSnackbar), findsNothing);
  });

  testWidgets('a chooser refresh overtaken by the session ending drops no '
      'snackbar', (tester) async {
    final h = AuthHarness();
    await signInOutsideTheApp(tester, h);
    h.server.offline = true;
    final bloc = h.newBloc();
    addTearDown(bloc.close);
    await pumpApp(tester, bloc);
    expect(find.byType(StaleDataBanner), findsOneWidget);

    h.server.offline = false;
    final hold = Completer<void>();
    h.server.holdNextMe = hold;
    await tester.tap(find.text('تحديث'));
    await tester.pump();
    // The session ends while GET /me is on the wire, and its answer arrives
    // before the next frame takes the chooser away.
    h.expiry.notify();
    hold.complete();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.byType(SunbulaSnackbar), findsNothing);
  });

  for (final ending in ['sign-out', 'session expiry']) {
    testWidgets('a snackbar waiting on an action goes on $ending', (
      tester,
    ) async {
      final h = AuthHarness(server: FakeAuthServer(roles: [teacherRole]));
      final bloc = h.newBloc();
      addTearDown(bloc.close);
      await pumpApp(tester, bloc);
      await signIn(tester);
      SunbulaSnackbar.show(
        tester.element(find.byType(MihrabTabBar)),
        title: 'لم يُرسل',
        actionLabel: 'إرسال الآن',
        onAction: () {},
      );
      await tester.pumpAndSettle();
      expect(find.byType(SunbulaSnackbar), findsOneWidget);

      if (ending == 'sign-out') {
        bloc.add(const SignOutRequested());
      } else {
        h.expiry.notify();
      }
      await tester.pumpAndSettle();

      expect(find.byType(SignInScreen), findsOneWidget);
      expect(find.byType(SunbulaSnackbar), findsNothing);
    });
  }
}
