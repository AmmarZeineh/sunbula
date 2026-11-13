import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/feedback/shimmer.dart';
import 'package:sunbula/core/design/motion/sunbula_motion.dart';
import 'package:sunbula/features/manager/presentation/guardian_invite_screen.dart';
import 'package:sunbula/features/manager/presentation/transfer_code_screen.dart';

import '../../../helpers/golden_harness.dart';
import '../manager_fakes.dart';

/// The form screens that load before they can be used: a shimmer first,
/// which gives way to what loaded with a cross-fade instead of in one frame.
void main() {
  Future<void> expectCrossFade(
    WidgetTester tester,
    Widget screen,
    Finder loaded,
  ) async {
    await pumpPhone(
      tester,
      screen,
      textScale: 1,
      settleFor: const Duration(milliseconds: 1),
    );
    expect(find.byType(Shimmer), findsOneWidget);

    await tester.pump();
    await tester.pump(SunbulaMotion.base ~/ 2);
    expect(find.byType(Shimmer), findsOneWidget);
    expect(loaded, findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(Shimmer), findsNothing);
    expect(loaded, findsOneWidget);
  }

  testWidgets('the transfer code fades in over its placeholder', (
    tester,
  ) async {
    await expectCrossFade(
      tester,
      TransferCodeScreen(
        student: studentOf('s-omar', 'عمر يوسف'),
        repository: FakeManagerRepository(),
      ),
      find.byKey(const ValueKey('transfer-code')),
    );
  });

  testWidgets('the guardians to invite fade in over their placeholder', (
    tester,
  ) async {
    await expectCrossFade(
      tester,
      GuardianInviteScreen(
        student: studentOf('s-omar', 'عمر يوسف'),
        repository: FakeManagerRepository(),
      ),
      find.text('خالد العلي'),
    );
  });
}
