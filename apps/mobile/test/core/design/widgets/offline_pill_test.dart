import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/offline_pill.dart';

import '../../../helpers/golden_harness.dart';

const _goldens = '../../../goldens';

const _offline = 'بلا إنترنت، كل شيء محفوظ على الهاتف';
const _unsent = 'بانتظار الإرسال، كل شيء محفوظ على الهاتف';

void main() {
  for (final scale in kTextScales) {
    testWidgets('golden on the header green at text scale $scale', (
      tester,
    ) async {
      await pumpGoldenSubject(
        tester,
        const Padding(
          padding: EdgeInsets.all(SunbulaSpace.xl),
          child: Column(
            children: [
              OfflinePill(unsentCount: 0, online: false),
              SizedBox(height: SunbulaSpace.md),
              OfflinePill(unsentCount: 3, online: true),
            ],
          ),
        ),
        textScale: scale,
        background: SunbulaColors.night,
      );

      await expectLater(
        goldenSubject,
        matchesGoldenFile('$_goldens/offline_pill_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }

  Future<void> pumpPill(
    WidgetTester tester, {
    required int unsentCount,
    required bool online,
  }) {
    return pumpGoldenSubject(
      tester,
      OfflinePill(unsentCount: unsentCount, online: online),
      textScale: 1,
    );
  }

  testWidgets('hides itself when online with nothing unsent', (tester) async {
    await pumpPill(tester, unsentCount: 0, online: true);

    expect(find.byType(Text), findsNothing);
    expect(tester.getSize(find.byType(OfflinePill)).height, 0);
  });

  testWidgets('says the work is saved while offline', (tester) async {
    await pumpPill(tester, unsentCount: 0, online: false);

    expect(find.text(_offline), findsOneWidget);
  });

  testWidgets('offline wins over unsent records', (tester) async {
    await pumpPill(tester, unsentCount: 4, online: false);

    expect(find.text(_offline), findsOneWidget);
    expect(find.text(_unsent), findsNothing);
  });

  testWidgets('shows unsent records while online', (tester) async {
    await pumpPill(tester, unsentCount: 2, online: true);

    expect(find.text(_unsent), findsOneWidget);
  });

  testWidgets('hugs its text instead of filling the row', (tester) async {
    await pumpPill(tester, unsentCount: 0, online: false);

    final pill = tester.getRect(
      find.descendant(
        of: find.byType(OfflinePill),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect(pill.width, lessThan(kNarrowWidth));
    // Right-to-left: the pill starts at the right edge.
    expect(pill.right, kNarrowWidth);
  });
}
