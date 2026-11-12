import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/widgets/mihrab_tab_bar.dart';

import '../../../helpers/golden_harness.dart';

const _goldens = '../../../goldens';

const _tabs = [
  MihrabTab(icon: Icons.group_outlined, label: 'الطلاب'),
  MihrabTab(icon: Icons.mosque_outlined, label: 'الحلقة'),
  MihrabTab(icon: Icons.person_outline, label: 'حسابي'),
];

void main() {
  for (final scale in kTextScales) {
    for (final (name, current) in [('center', 1), ('side', 2)]) {
      testWidgets('golden with the $name tab current at text scale $scale', (
        tester,
      ) async {
        await pumpGoldenSubject(
          tester,
          MihrabTabBar(
            tabs: _tabs,
            centerIndex: 1,
            currentIndex: current,
            onTap: (_) {},
          ),
          textScale: scale,
        );

        await expectLater(
          goldenSubject,
          matchesGoldenFile(
            '$_goldens/mihrab_tab_bar_${name}_${scaleTag(scale)}.png',
          ),
        );
      }, tags: 'golden');
    }
  }

  Future<List<int>> pumpBar(WidgetTester tester, {double bottomInset = 0}) {
    final taps = <int>[];
    return pumpPhone(
      tester,
      Scaffold(
        body: const SizedBox.expand(),
        bottomNavigationBar: MihrabTabBar(
          tabs: _tabs,
          centerIndex: 1,
          currentIndex: 1,
          onTap: taps.add,
        ),
      ),
      textScale: 1,
      height: 690,
      bottomInset: bottomInset,
    ).then((_) => taps);
  }

  testWidgets('reports the tapped index, first tab on the right', (
    tester,
  ) async {
    final taps = await pumpBar(tester);

    expect(
      tester.getCenter(find.text('الطلاب')).dx,
      greaterThan(tester.getCenter(find.text('حسابي')).dx),
    );
    await tester.tap(find.text('حسابي'));
    await tester.tap(find.byIcon(Icons.mosque_outlined));
    await tester.tap(find.byIcon(Icons.group_outlined));
    expect(taps, [2, 1, 0]);
  });

  testWidgets('raises the center bubble above the bar', (tester) async {
    await pumpBar(tester);

    final bar = tester.getRect(find.byType(MihrabTabBar));
    final bubbleIcon = tester.getRect(find.byIcon(Icons.mosque_outlined));
    final sideIcon = tester.getRect(find.byIcon(Icons.group_outlined));

    expect(bar.height, MihrabTabBar.overhang + MihrabTabBar.barHeight);
    expect(bubbleIcon.center.dy, lessThan(sideIcon.center.dy));
  });

  testWidgets('the space beside the bubble lets taps through', (tester) async {
    final taps = await pumpBar(tester);
    final bar = tester.getRect(find.byType(MihrabTabBar));
    final side = tester.getCenter(find.text('الطلاب'));

    await tester.tapAt(Offset(side.dx, bar.top + 4));
    expect(taps, isEmpty);
  });

  testWidgets('grows by the bottom safe area', (tester) async {
    await pumpBar(tester, bottomInset: 34);

    expect(
      tester.getSize(find.byType(MihrabTabBar)).height,
      MihrabTabBar.overhang + MihrabTabBar.barHeight + 34,
    );
  });

  for (final scale in kTextScales) {
    testWidgets('keeps room under the center label at text scale $scale', (
      tester,
    ) async {
      await pumpGoldenSubject(
        tester,
        MihrabTabBar(
          tabs: _tabs,
          centerIndex: 1,
          currentIndex: 1,
          onTap: (_) {},
        ),
        textScale: scale,
      );

      final bar = tester.getRect(find.byType(MihrabTabBar));
      final label = tester.getRect(find.text('الحلقة'));
      // The letters' tails (such as the ق) hang below the line box.
      expect(bar.bottom - label.bottom, greaterThanOrEqualTo(6));
    });
  }

  testWidgets('marks the current tab as a selected button', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester);

    expect(
      tester.getSemantics(find.text('الحلقة')),
      isSemantics(isButton: true, isSelected: true, label: 'الحلقة'),
    );
    expect(
      tester.getSemantics(find.text('حسابي')),
      isSemantics(isButton: true, isSelected: false, label: 'حسابي'),
    );
    semantics.dispose();
  });
}
