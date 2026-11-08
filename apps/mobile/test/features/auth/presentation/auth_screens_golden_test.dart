import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/auth/presentation/redeem_invite_screen.dart';
import 'package:sunbula/features/auth/presentation/sign_in_screen.dart';

import '../../../helpers/golden_harness.dart';
import '../auth_harness.dart';

const _goldens = '../../../goldens';

Future<void> pumpAuthScreen(
  WidgetTester tester,
  Widget screen, {
  required double textScale,
  FakeAuthServer? server,
}) async {
  final bloc = AuthHarness(server: server).newBloc()..add(const AuthStarted());
  addTearDown(bloc.close);
  await pumpPhone(
    tester,
    RepaintBoundary(
      child: BlocProvider.value(value: bloc, child: screen),
    ),
    textScale: textScale,
    height: 690,
    topInset: 28,
  );
}

void main() {
  for (final scale in kTextScales) {
    testWidgets('sign-in at text scale $scale', (tester) async {
      await pumpAuthScreen(
        tester,
        SignInScreen(onOpenInvite: () async {}),
        textScale: scale,
      );
      await tester.enterText(find.byType(TextField).first, '0944 123 456');
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(RepaintBoundary).first,
        matchesGoldenFile('$_goldens/sign_in_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('invite code step with the wrong-code error', (tester) async {
    await pumpAuthScreen(
      tester,
      const RedeemInviteScreen(),
      textScale: 1,
      server: FakeAuthServer(redeemError: 'INVALID_INVITE'),
    );
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '0944 123 456');
    await tester.enterText(fields.at(1), 'K7MQ2X9P');
    await tester.pump();
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    await tester.enterText(fields.at(0), 'secret-123');
    await tester.enterText(fields.at(1), 'secret-123');
    await tester.tap(find.text('إنشاء الحساب والدخول'));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('$_goldens/invite_code_error_1.0.png'),
    );
  }, tags: 'golden');
}
