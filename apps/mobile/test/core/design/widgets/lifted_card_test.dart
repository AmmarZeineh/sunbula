import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/arched_header.dart';
import 'package:sunbula/core/design/widgets/lifted_card.dart';
import 'package:sunbula/core/design/widgets/monogram_avatar.dart';
import 'package:sunbula/core/design/widgets/primary_button.dart';

import '../../../helpers/golden_harness.dart';

const _goldens = '../../../goldens';

const _headerKey = ValueKey<String>('header');
const _cardKey = ValueKey<String>('card');

Widget _nextStudent() => Row(
  children: [
    const MonogramAvatar('أحمد خالد', emphasized: true, large: true),
    const SizedBox(width: SunbulaSpace.md),
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'التالي',
            style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
          ),
          const Text('أحمد خالد', style: SunbulaType.nameLarge),
          Text(
            'آخر مرة: النبأ، صفحة ٥٨٢',
            style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
          ),
        ],
      ),
    ),
    const SizedBox(width: SunbulaSpace.md),
    PrimaryButton(label: 'ابدأ التسميع', onPressed: () {}),
  ],
);

void main() {
  for (final scale in kTextScales) {
    testWidgets('golden over the header at text scale $scale', (tester) async {
      await pumpGoldenSubject(
        tester,
        Column(
          children: [
            const ArchedHeader(
              title: 'حلقة الفجر',
              subtitle: 'الثلاثاء، ١٠ نوفمبر',
            ),
            LiftedCard(child: _nextStudent()),
            const SizedBox(height: SunbulaSpace.xl),
          ],
        ),
        textScale: scale,
      );

      await expectLater(
        goldenSubject,
        matchesGoldenFile('$_goldens/lifted_card_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }

  Future<void> pumpOverlap(WidgetTester tester, VoidCallback onCardTap) {
    return pumpGoldenSubject(
      tester,
      Column(
        children: [
          const ArchedHeader(key: _headerKey, title: 'حلقة الفجر'),
          LiftedCard(
            padding: EdgeInsets.zero,
            child: GestureDetector(
              key: _cardKey,
              behavior: HitTestBehavior.opaque,
              onTap: onCardTap,
              child: const SizedBox(height: 60),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
      textScale: 1,
    );
  }

  testWidgets('overlaps the header by 14 pt', (tester) async {
    await pumpOverlap(tester, () {});

    final header = tester.getRect(find.byKey(_headerKey));
    final card = tester.getRect(find.byKey(_cardKey));
    // The card's 1 pt border sits between its top edge and the child.
    expect(card.top, header.bottom - LiftedCard.overlap + 1);
    expect(LiftedCard.overlap, 14);
    expect(
      tester.getSize(goldenSubject).height,
      header.height + (60 + 2) - LiftedCard.overlap + 40,
    );
  });

  testWidgets('takes taps on the part that covers the header', (tester) async {
    var taps = 0;
    await pumpOverlap(tester, () => taps++);
    final header = tester.getRect(find.byKey(_headerKey));

    await tester.tapAt(Offset(header.center.dx, header.bottom - 6));
    expect(taps, 1);

    await tester.tapAt(Offset(header.center.dx, header.bottom - 20));
    expect(taps, 1);
  });
}
