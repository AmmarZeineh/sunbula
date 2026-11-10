import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/class_session/presentation/class_session_bloc.dart';

import '../../../helpers/golden_harness.dart';
import 'class_session_fakes.dart';
import 'class_session_screen_harness.dart';

const _goldens = '../../../goldens';

void main() {
  for (final scale in kTextScales) {
    testWidgets('class attendance step at text scale $scale', (tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(), textScale: scale);

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/class_attendance_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');

    testWidgets(
      'class recitation step with the end card at text scale $scale',
      (tester) async {
        final h = ScreenHarness();
        await h.pump(tester, mixedSession(recited: true), textScale: scale);
        expect((h.bloc.state as ClassSessionReady).step, ClassStep.recitation);

        await expectLater(
          goldenApp,
          matchesGoldenFile(
            '$_goldens/class_recitation_end_card_${scaleTag(scale)}.png',
          ),
        );
      },
      tags: 'golden',
    );

    testWidgets('class summary at text scale $scale', (tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(recited: true), textScale: scale);
      await tester.tap(find.text('إنهاء الجلسة'));
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/class_summary_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }
}
