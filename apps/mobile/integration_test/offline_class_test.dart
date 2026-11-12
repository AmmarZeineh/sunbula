// The offline class, end to end: the real app on a simulator or emulator,
// against the local API stack over real HTTP. Run it with
// tool/run_journey.sh, which starts the stack, creates the admin and checks
// the server's notification outbox afterwards (see README.md).

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sunbula/app/app.dart';
import 'package:sunbula/app/di.dart';
import 'package:sunbula/app/licenses.dart';
import 'package:sunbula/core/config/api_base_url.dart';
import 'package:sunbula/core/format/arabic_format.dart';
import 'package:sunbula/core/storage/token_store.dart';
import 'package:sunbula/features/auth/data/profile_store.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula_api/sunbula_api.dart';

import 'support/journey_seed.dart';
import 'support/switchable_network.dart';

/// Pumps until [finder] finds something: the app waits on real HTTP here,
/// which pumpAndSettle does not wait for.
Future<void> waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(end)) {
      throw TestFailure('Timed out waiting for $finder');
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Pumps until [finder] finds nothing.
Future<void> waitForGone(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final end = DateTime.now().add(timeout);
  while (finder.evaluate().isNotEmpty) {
    if (DateTime.now().isAfter(end)) {
      throw TestFailure('Timed out waiting for $finder to go');
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  await waitFor(tester, find.text(text));
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

Future<void> signIn(WidgetTester tester, String phone, String password) async {
  await waitFor(tester, find.text('دخول'));
  final fields = find.byType(EditableText);
  await tester.enterText(fields.at(0), phone);
  await tester.enterText(fields.at(1), password);
  await tester.tap(find.text('دخول'));
  await tester.pumpAndSettle();
}

Future<void> signOut(WidgetTester tester) async {
  await tapText(tester, 'حسابي');
  await tapText(tester, 'تسجيل الخروج');
  await waitFor(tester, find.text('دخول'));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('an offline class reaches the guardian once back online', (
    tester,
  ) async {
    final world = await seedJourney(apiBaseUrl());
    // Read by tool/run_journey.sh to check the server's outbox.
    debugPrint('JOURNEY_CIRCLE=${world.circleId}');

    // A clean phone: no session left by an earlier run.
    await SecureTokenStore().clear();
    await SecureProfileStore().clear();
    registerFontLicenses();
    await initArabicFormatting();
    final network = SwitchableNetwork();
    await configureDependencies(pushAvailable: false, connectivity: network);
    sl<SunbulaApi>().dio.interceptors.insert(0, network);
    await tester.pumpWidget(
      SunbulaApp(authBloc: sl<AuthBloc>()..add(const AuthStarted())),
    );

    // 1. The manager who also teaches signs in: the chooser asks which role.
    await signIn(tester, world.teacherPhone, world.password);
    await waitFor(tester, find.text('بأي صفة تريد الدخول اليوم؟'));
    expect(find.text('مدير'), findsOneWidget);
    expect(find.text('أستاذ'), findsOneWidget);
    await tapText(tester, world.circleName);

    // The class is fetched while online, then the network goes.
    final [omar, zaid, mustafa] = world.students.keys.toList();
    await waitFor(tester, find.byKey(ValueKey('present-$omar')));
    network.online = false;

    // 2. Offline: attendance (Mustafa absent), then Omar recites 78:1–40 with
    // one word forgotten.
    await tester.tap(find.byKey(ValueKey('present-$omar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('present-$zaid')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('absent-$mustafa')));
    await tester.pumpAndSettle();
    await tapText(tester, 'بدء التسميع');
    await tapText(tester, 'ابدأ التسميع');

    await waitFor(tester, find.text('من أين يبدأ؟'));
    await tester.enterText(find.byType(EditableText), 'النبأ');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('start-surah-78')));
    await tester.pumpAndSettle();
    expect(find.text(world.students[omar]!), findsWidgets);

    // 78:2, its first word.
    await tester.tap(find.byKey(const ValueKey(WordRef(78, 2, 1))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mistake-FORGOT')));
    await tester.pumpAndSettle();

    await tapText(tester, 'إنهاء التسميع');
    await tester.tap(find.byKey(const ValueKey('edit-range')));
    await tester.pumpAndSettle();
    for (var i = 0; i < 10; i++) {
      await tester.tap(find.byKey(const ValueKey('إلى-more')));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    await tapText(tester, 'تم');
    // The surah name and its ayah are kept on one line.
    expect(find.text('من النبإ\u00a0١ إلى النبإ\u00a0٤٠'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('grade-VERY_GOOD')));
    await tester.pumpAndSettle();
    await tapText(tester, 'حفظ وإرسال للأهل');
    await waitFor(tester, find.text('حُفظ التسميع'));

    // 3. Four records wait on the phone, and sign-out is refused.
    await tapText(tester, 'حسابي');
    // Counted by record: three attendance marks and the recitation.
    await waitFor(tester, find.text('٤ سجلات لم تُرسل'));
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pump();
    expect(find.text('بعد إرسال السجلات'), findsNWidgets(2));
    expect(find.text('دخول'), findsNothing);

    // 4. Back online: the queue drains by itself.
    network.online = true;
    await waitForGone(tester, find.byKey(const ValueKey('unsent-card')));
    await tester.pumpAndSettle();

    // 5. The guardian sees the recitation and its mistake.
    await signOut(tester);
    await signIn(tester, world.guardianPhone, world.password);
    await tapText(tester, world.students[omar]!);
    await waitFor(tester, find.text('تسميع اليوم'));
    await tapText(tester, 'عرض الصفحة والأخطاء');
    await waitFor(tester, find.textContaining('نسيان'));

    // Back out of the pushed pages to the tabs.
    final back = find.byKey(const ValueKey('header-back'));
    while (find.text('حسابي').evaluate().isEmpty &&
        back.evaluate().isNotEmpty) {
      // The button sits in the raised header, whose hit test the tester's
      // offset check does not follow; the loop checks the tabs come back.
      await tester.tap(back.last, warnIfMissed: false);
      await tester.pumpAndSettle();
    }
    await signOut(tester);
  });
}
