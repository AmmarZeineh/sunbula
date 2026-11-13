import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/feedback/arch_veil_view.dart';
import 'package:sunbula/core/design/feedback/sunbula_snackbar.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/auth/presentation/redeem_invite_screen.dart';
import 'package:sunbula/features/auth/presentation/sign_in_screen.dart';

import '../../../helpers/golden_harness.dart';
import '../auth_harness.dart';

Future<AuthBloc> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  FakeAuthServer? server,
  double textScale = 1,
}) async {
  final bloc = AuthHarness(server: server).newBloc()..add(const AuthStarted());
  addTearDown(bloc.close);
  await pumpPhone(
    tester,
    BlocProvider.value(value: bloc, child: screen),
    textScale: textScale,
    height: 690,
    topInset: 24,
  );
  return bloc;
}

Finder field(int index) => find.byType(TextField).at(index);

/// The border color of the [index]th Sunbula text field.
Color borderOf(WidgetTester tester, int index) {
  final box = tester.widget<AnimatedContainer>(
    find.ancestor(of: field(index), matching: find.byType(AnimatedContainer)),
  );
  return (box.decoration! as BoxDecoration).border!.top.color;
}

Color snackbarEdge(WidgetTester tester) =>
    tester.widget<ColoredBox>(find.byKey(SunbulaSnackbar.edgeKey)).color;

void main() {
  group('sign-in', () {
    for (final scale in kTextScales) {
      testWidgets('shows the approved copy at text scale $scale', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          SignInScreen(onOpenInvite: () async {}),
          textScale: scale,
        );

        expect(tester.takeException(), isNull);
        for (final text in [
          'سنبلة',
          'متابعة حفظ القرآن الكريم في المسجد',
          'تسجيل الدخول',
          'أدخل رقم هاتفك وكلمة المرور',
          'رقم الهاتف',
          'كلمة المرور',
          'إظهار',
          'دخول',
          'وصلني رمز دعوة',
        ]) {
          expect(find.text(text), findsOneWidget, reason: text);
        }
        final note = find.text(
          'نسيت كلمة المرور؟ اطلب من مدير المسجد رمزًا جديدًا',
        );
        await tester.scrollUntilVisible(
          note,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        expect(note, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('sign-in shows the arch veil while waiting and blocks taps', (
      tester,
    ) async {
      final server = FakeAuthServer(roles: [teacherRole]);
      var opened = 0;
      final bloc = await pumpScreen(
        tester,
        SignInScreen(onOpenInvite: () async => opened++),
        server: server,
      );
      server.holdNextMe = Completer<void>();
      final hold = server.holdNextMe!;

      await tester.enterText(field(0), '0944 123 456');
      await tester.enterText(field(1), 'secret-123');
      await tester.tap(find.text('دخول'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(ArchVeilView), findsOneWidget);
      expect(find.text('جارٍ الدخول'), findsOneWidget);
      expect(
        tester.widget<TextField>(field(1)).focusNode?.hasFocus ?? false,
        isFalse,
        reason: 'no typing under the veil',
      );
      await tester.tap(find.text('وصلني رمز دعوة'), warnIfMissed: false);
      await tester.tap(find.text('دخول'), warnIfMissed: false);
      await tester.pump();
      expect(opened, 0);
      expect(
        server.calls.where((c) => c == 'POST /api/v1/auth/login'),
        hasLength(1),
      );

      hold.complete();
      await tester.pumpAndSettle();
      expect(bloc.state, isA<AuthSignedIn>());
      expect(find.byType(ArchVeilView), findsNothing);
    });

    testWidgets('after a wrong password, too many tries says so', (
      tester,
    ) async {
      final server = FakeAuthServer(loginError: 'INVALID_CREDENTIALS');
      await pumpScreen(
        tester,
        SignInScreen(onOpenInvite: () async {}),
        server: server,
      );
      await tester.enterText(field(0), '0944 123 456');
      await tester.enterText(field(1), 'wrong-pass');
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();

      server
        ..loginError = 'TOO_MANY_REQUESTS'
        ..loginStatus = 429;
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();

      expect(find.text(arabic.error_TOO_MANY_REQUESTS), findsOneWidget);
      expect(find.text(arabic.error_INVALID_CREDENTIALS), findsNothing);
    });

    testWidgets('wrong password drops the rose snackbar and marks the field', (
      tester,
    ) async {
      final server = FakeAuthServer(loginError: 'INVALID_CREDENTIALS');
      await pumpScreen(
        tester,
        SignInScreen(onOpenInvite: () async {}),
        server: server,
      );

      await tester.enterText(field(0), '0944 123 456');
      await tester.enterText(field(1), 'wrong-pass');
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();

      expect(find.text(arabic.error_INVALID_CREDENTIALS), findsOneWidget);
      expect(snackbarEdge(tester), SunbulaColors.rose);
      expect(borderOf(tester, 1), SunbulaColors.rose);
      expect(borderOf(tester, 0), isNot(SunbulaColors.rose));

      // Editing the password clears its mark.
      await tester.enterText(field(1), 'wrong-pass2');
      await tester.pump();
      expect(borderOf(tester, 1), isNot(SunbulaColors.rose));
      await tester.pump(SunbulaSnackbar.duration);
      await tester.pumpAndSettle();
    });

    testWidgets('no internet on sign-in drops the snackbar', (tester) async {
      final server = FakeAuthServer();
      final bloc = await pumpScreen(
        tester,
        SignInScreen(onOpenInvite: () async {}),
        server: server,
      );
      server.offline = true;

      await tester.enterText(field(0), '0944 123 456');
      await tester.enterText(field(1), 'secret-123');
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();

      expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
      expect(find.text('تحقق من الاتصال ثم حاول مجددًا'), findsOneWidget);
      expect(find.byType(ArchVeilView), findsNothing);
      expect(bloc.state, isA<AuthSignedOut>());
      await tester.pump(SunbulaSnackbar.duration);
      await tester.pumpAndSettle();
      expect(find.text('لا يوجد اتصال بالإنترنت'), findsNothing);
    });

    testWidgets('sign-in with an empty phone marks the field, sends nothing', (
      tester,
    ) async {
      final server = FakeAuthServer();
      await pumpScreen(
        tester,
        SignInScreen(onOpenInvite: () async {}),
        server: server,
      );

      await tester.enterText(field(1), 'secret-123');
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();

      expect(borderOf(tester, 0), SunbulaColors.rose);
      expect(find.text(arabic.validationRequired), findsOneWidget);
      expect(find.byType(SunbulaSnackbar), findsNothing);
      expect(server.calls, isNot(contains('POST /api/v1/auth/login')));

      // From now on the message follows each edit of the field.
      await tester.enterText(field(0), '0944');
      await tester.pump();
      expect(find.text(arabic.error_INVALID_PHONE), findsOneWidget);
      await tester.enterText(field(0), '0944 123 456');
      await tester.pump();
      expect(borderOf(tester, 0), isNot(SunbulaColors.rose));
      // The message fades out as its line closes.
      await tester.pumpAndSettle();
      expect(find.text(arabic.error_INVALID_PHONE), findsNothing);
    });

    testWidgets('sends the phone as typed', (tester) async {
      final server = FakeAuthServer(roles: [teacherRole]);
      final bloc = await pumpScreen(
        tester,
        SignInScreen(onOpenInvite: () async {}),
        server: server,
      );

      await tester.enterText(field(0), '+963 944-123-456');
      await tester.enterText(field(1), 'secret-123');
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();

      expect(bloc.state, isA<AuthSignedIn>());
      expect(server.bodies.first, {
        'phone': '+963 944-123-456',
        'password': 'secret-123',
      });
    });

    testWidgets('the show and hide toggle is a full-size tap target', (
      tester,
    ) async {
      for (final scale in kTextScales) {
        await pumpScreen(
          tester,
          SignInScreen(onOpenInvite: () async {}),
          textScale: scale,
        );
        final target = tester.getSize(
          find
              .ancestor(
                of: find.text('إظهار'),
                matching: find.byType(GestureDetector),
              )
              .first,
        );
        expect(target.width, greaterThanOrEqualTo(48));
        expect(target.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('the password can be shown and hidden again', (tester) async {
      await pumpScreen(tester, SignInScreen(onOpenInvite: () async {}));
      bool obscured() => tester.widget<TextField>(field(1)).obscureText;

      expect(obscured(), isTrue);
      await tester.tap(find.text('إظهار'));
      await tester.pump();
      expect(obscured(), isFalse);
      await tester.tap(find.text('إخفاء'));
      await tester.pump();
      expect(obscured(), isTrue);
    });

    testWidgets('the invite link opens the invite', (tester) async {
      var opened = 0;
      await pumpScreen(
        tester,
        SignInScreen(onOpenInvite: () async => opened++),
      );

      await tester.tap(find.text('وصلني رمز دعوة'));
      await tester.pump();

      expect(opened, 1);
    });
  });

  group('invite', () {
    Future<void> fillStepOne(WidgetTester tester) async {
      await tester.enterText(field(0), '0944 123 456');
      await tester.enterText(field(1), 'k7m-q2x9p');
      await tester.pump();
    }

    for (final scale in kTextScales) {
      testWidgets('step 1 shows the approved copy at text scale $scale', (
        tester,
      ) async {
        await pumpScreen(tester, const RedeemInviteScreen(), textScale: scale);

        expect(tester.takeException(), isNull);
        for (final text in [
          'أهلًا بك',
          'لقد دُعيت إلى سنبلة',
          'رمز الدعوة',
          'اكتب رقم هاتفك والرمز الذي وصلك على واتساب',
          'رقم الهاتف',
          'الرمز',
          'متابعة',
        ]) {
          expect(find.text(text), findsOneWidget, reason: text);
        }
      });
    }

    testWidgets('the code is eight letters and digits, in capitals', (
      tester,
    ) async {
      await pumpScreen(tester, const RedeemInviteScreen());

      await fillStepOne(tester);

      expect(tester.widget<TextField>(field(1)).controller!.text, 'K7MQ2X9P');
      for (final c in 'K7MQ2X9P'.split('')) {
        expect(find.text(c), findsOneWidget);
      }
    });

    testWidgets('a pasted code fills all eight boxes, without spaces or '
        'dashes', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.getData' => {'text': ' k7mq-2x9p '},
          'Clipboard.hasStrings' => {'value': true},
          _ => null,
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpScreen(tester, const RedeemInviteScreen());
      final codeField = tester.widget<TextField>(field(1));
      expect(codeField.enableInteractiveSelection, isTrue);

      await tester.tap(field(1));
      await tester.pump();
      final editable = tester.state<EditableTextState>(
        find.descendant(of: field(1), matching: find.byType(EditableText)),
      );
      await editable.pasteText(SelectionChangedCause.toolbar);
      await tester.pumpAndSettle();

      expect(codeField.controller!.text, 'K7MQ2X9P');
      for (final c in 'K7MQ2X9P'.split('')) {
        expect(find.text(c), findsOneWidget);
      }
    });

    testWidgets('long-pressing the code offers paste without selection '
        'handles', (tester) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async => switch (call.method) {
          'Clipboard.getData' => {'text': 'k7mq-2x9p'},
          'Clipboard.hasStrings' => {'value': true},
          _ => null,
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpScreen(tester, const RedeemInviteScreen());
      final codeField = tester.widget<TextField>(field(1));
      expect(
        codeField.selectionControls!.getHandleSize(20),
        Size.zero,
        reason: 'no handles over the boxes',
      );

      await tester.longPress(field(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('لصق'));
      await tester.pumpAndSettle();

      expect(codeField.controller!.text, 'K7MQ2X9P');
      for (final c in 'K7MQ2X9P'.split('')) {
        expect(find.text(c), findsOneWidget);
      }
    });

    testWidgets('continue with a wrong phone or short code says why under '
        'each', (tester) async {
      await pumpScreen(tester, const RedeemInviteScreen());

      await tester.enterText(field(0), '0944');
      await tester.enterText(field(1), 'K7MQ2X9');
      await tester.tap(find.text('متابعة'));
      await tester.pumpAndSettle();

      expect(find.text('رمز الدعوة'), findsOneWidget);
      expect(find.text(arabic.error_INVALID_PHONE), findsOneWidget);
      expect(find.text(arabic.error_INVALID_INVITE), findsOneWidget);
      expect(find.byType(SunbulaSnackbar), findsNothing);
    });

    testWidgets('continue waits for the phone and the whole code', (
      tester,
    ) async {
      await pumpScreen(tester, const RedeemInviteScreen());
      Future<void> tapContinue() async {
        await tester.tap(find.text('متابعة'));
        await tester.pumpAndSettle();
      }

      await tester.enterText(field(1), 'K7MQ2X9');
      await tapContinue();
      expect(find.text('رمز الدعوة'), findsOneWidget);

      await fillStepOne(tester);
      await tapContinue();
      expect(find.text('خطوة أخيرة'), findsOneWidget);
      for (final text in [
        'اختر كلمة مرور لحسابك',
        'كلمة المرور',
        'ثمانية أحرف على الأقل. ستستخدمها في كل مرة تدخل فيها',
        'تأكيد كلمة المرور',
        'أعد كتابتها',
        'إنشاء الحساب والدخول',
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
    });

    Future<void> toStepTwo(WidgetTester tester) async {
      await fillStepOne(tester);
      await tester.tap(find.text('متابعة'));
      await tester.pumpAndSettle();
    }

    testWidgets('step 2 fits at text scale 1.3, with an error showing', (
      tester,
    ) async {
      await pumpScreen(tester, const RedeemInviteScreen(), textScale: 1.3);
      await toStepTwo(tester);
      await tester.enterText(field(0), 'short');
      await tester.enterText(field(1), 'short');
      await tester.tap(find.text('إنشاء الحساب والدخول'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      for (final text in [
        'خطوة أخيرة',
        'اختر كلمة مرور لحسابك',
        'ثمانية أحرف على الأقل. ستستخدمها في كل مرة تدخل فيها',
        'تأكيد كلمة المرور',
        'إنشاء الحساب والدخول',
        arabic.error_PASSWORD_TOO_SHORT,
      ]) {
        expect(find.text(text), findsWidgets, reason: text);
      }
    });

    Future<void> submitPasswords(
      WidgetTester tester,
      String password,
      String confirm,
    ) async {
      await tester.enterText(field(0), password);
      await tester.enterText(field(1), confirm);
      await tester.tap(find.text('إنشاء الحساب والدخول'));
      await tester.pumpAndSettle();
    }

    testWidgets('a password under eight characters is refused before '
        'sending', (tester) async {
      final server = FakeAuthServer();
      await pumpScreen(tester, const RedeemInviteScreen(), server: server);
      await toStepTwo(tester);

      await submitPasswords(tester, 'short12', 'short12');

      expect(find.text(arabic.error_PASSWORD_TOO_SHORT), findsOneWidget);
      expect(server.calls, isNot(contains('POST /api/v1/auth/redeem')));
    });

    testWidgets('a confirmation that differs is refused before sending', (
      tester,
    ) async {
      final server = FakeAuthServer();
      await pumpScreen(tester, const RedeemInviteScreen(), server: server);
      await toStepTwo(tester);

      await submitPasswords(tester, 'secret-123', 'secret-124');

      expect(find.text(arabic.invitePasswordMismatch), findsOneWidget);
      expect(server.calls, isNot(contains('POST /api/v1/auth/redeem')));
    });

    testWidgets('redeem with wrong code shows error_INVALID_INVITE on the '
        'code step', (tester) async {
      final server = FakeAuthServer(redeemError: 'INVALID_INVITE');
      await pumpScreen(tester, const RedeemInviteScreen(), server: server);
      await toStepTwo(tester);

      await submitPasswords(tester, 'secret-123', 'secret-123');

      expect(find.text('رمز الدعوة'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(SunbulaSnackbar),
          matching: find.text('الرمز غير صحيح. تأكد منه أو اطلب رمزًا جديدًا'),
        ),
        findsOneWidget,
      );
      expect(server.bodies.last, {
        'phone': '0944 123 456',
        'code': 'K7MQ2X9P',
        'password': 'secret-123',
      });
    });

    testWidgets('a server error about the password stays on the password '
        'step', (tester) async {
      final server = FakeAuthServer(redeemError: 'PASSWORD_TOO_SHORT');
      await pumpScreen(tester, const RedeemInviteScreen(), server: server);
      await toStepTwo(tester);

      await submitPasswords(tester, 'secret-123', 'secret-123');

      expect(find.text('خطوة أخيرة'), findsOneWidget);
      expect(find.text(arabic.error_PASSWORD_TOO_SHORT), findsOneWidget);
    });

    testWidgets('back on the password step returns to the code step', (
      tester,
    ) async {
      await pumpScreen(tester, const RedeemInviteScreen());
      await toStepTwo(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text('رمز الدعوة'), findsOneWidget);
      expect(tester.widget<TextField>(field(1)).controller!.text, 'K7MQ2X9P');
    });
  });
}
