import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/outline_button.dart';

import '../../../helpers/golden_harness.dart';

const _goldens = '../../../goldens';

void main() {
  for (final scale in kTextScales) {
    testWidgets('golden at text scale $scale', (tester) async {
      await pumpGoldenSubject(
        tester,
        Padding(
          padding: const EdgeInsets.all(SunbulaSpace.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlineButton(label: 'إنهاء الجلسة', onPressed: () {}),
              const SizedBox(height: SunbulaSpace.sm),
              OutlineButton(
                label: 'إنهاء الجلسة',
                onPressed: () {},
                expanded: true,
              ),
              const SizedBox(height: SunbulaSpace.sm),
              OutlineButton.compact(label: 'تسميع', onPressed: () {}),
              const SizedBox(height: SunbulaSpace.sm),
              const OutlineButton.compact(label: 'تسميع', onPressed: null),
            ],
          ),
        ),
        textScale: scale,
      );

      await expectLater(
        goldenSubject,
        matchesGoldenFile('$_goldens/outline_button_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('calls onPressed when tapped', (tester) async {
    var presses = 0;
    await pumpGoldenSubject(
      tester,
      Column(
        children: [
          OutlineButton(label: 'إنهاء الجلسة', onPressed: () => presses++),
          OutlineButton.compact(label: 'تسميع', onPressed: () => presses++),
        ],
      ),
      textScale: 1,
    );

    await tester.tap(find.text('إنهاء الجلسة'));
    await tester.tap(find.text('تسميع'));
    expect(presses, 2);
  });

  testWidgets('the compact button keeps a 48 pt tap target', (tester) async {
    await pumpGoldenSubject(
      tester,
      Center(
        child: OutlineButton.compact(label: 'تسميع', onPressed: () {}),
      ),
      textScale: 1,
    );

    expect(
      tester.getSize(find.byType(OutlineButton)).height,
      greaterThanOrEqualTo(48),
    );
  });

  testWidgets('expanded fills the width', (tester) async {
    await pumpGoldenSubject(
      tester,
      OutlineButton(label: 'إنهاء الجلسة', onPressed: () {}, expanded: true),
      textScale: 1,
    );

    expect(tester.getSize(find.byType(OutlineButton)).width, kNarrowWidth);
  });
}
