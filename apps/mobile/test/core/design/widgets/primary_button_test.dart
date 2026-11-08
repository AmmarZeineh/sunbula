import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/primary_button.dart';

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
              PrimaryButton(label: 'ابدأ التسميع', onPressed: () {}),
              const SizedBox(height: SunbulaSpace.sm),
              PrimaryButton(label: 'تم', onPressed: () {}, expanded: true),
              const SizedBox(height: SunbulaSpace.sm),
              const PrimaryButton(label: 'ابدأ التسميع', onPressed: null),
            ],
          ),
        ),
        textScale: scale,
      );

      await expectLater(
        goldenSubject,
        matchesGoldenFile('$_goldens/primary_button_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('calls onPressed when tapped', (tester) async {
    var presses = 0;
    await pumpGoldenSubject(
      tester,
      PrimaryButton(label: 'ابدأ التسميع', onPressed: () => presses++),
      textScale: 1,
    );

    await tester.tap(find.text('ابدأ التسميع'));
    expect(presses, 1);
  });

  testWidgets('is disabled without onPressed', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpGoldenSubject(
      tester,
      const PrimaryButton(label: 'ابدأ التسميع', onPressed: null),
      textScale: 1,
    );

    expect(
      tester.getSemantics(find.text('ابدأ التسميع')),
      isSemantics(isButton: true, isEnabled: false),
    );
    semantics.dispose();
  });

  testWidgets('keeps a 48 pt tap target', (tester) async {
    await pumpGoldenSubject(
      tester,
      Center(
        child: PrimaryButton(label: 'تم', onPressed: () {}),
      ),
      textScale: 1,
    );

    final size = tester.getSize(find.byType(PrimaryButton));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(size.width, greaterThanOrEqualTo(48));
  });

  testWidgets('expanded fills the width', (tester) async {
    await pumpGoldenSubject(
      tester,
      PrimaryButton(label: 'تم', onPressed: () {}, expanded: true),
      textScale: 1,
    );

    expect(tester.getSize(find.byType(PrimaryButton)).width, kNarrowWidth);
  });
}
