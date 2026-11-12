import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/monogram_avatar.dart';
import 'package:sunbula/core/design/widgets/outline_button.dart';
import 'package:sunbula/core/design/widgets/section_header.dart';

import '../../../helpers/golden_harness.dart';

const _goldens = '../../../goldens';

const _longName = 'عبد الرحمن بن محمد بن عبد الله آل سعيدان';

/// A list row as the class screen draws it: monogram, name, detail, action.
/// The compact button's 48 pt tap target reaches 9 pt past its outline, so
/// 5 pt of vertical padding keeps the mockup's 59 pt row.
Widget _row(String name, String detail, {bool emphasized = false}) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.xs, vertical: 5),
  child: Row(
    children: [
      MonogramAvatar(name, emphasized: emphasized),
      const SizedBox(width: SunbulaSpace.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              style: SunbulaType.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              detail,
              style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      const SizedBox(width: SunbulaSpace.md),
      OutlineButton.compact(label: 'تسميع', onPressed: () {}),
    ],
  ),
);

void main() {
  test('the long name has 40 characters', () {
    expect(_longName.length, 40);
  });

  group('monogramOf', () {
    test('takes the first two letters of the first name', () {
      expect(monogramOf('أحمد خالد'), 'أح');
      expect(monogramOf('يوسف سامر'), 'يو');
      expect(monogramOf('مصطفى علي'), 'مص');
    });

    test('ignores surrounding and repeated spaces', () {
      expect(monogramOf('   عمر    يوسف  '), 'عم');
    });

    test('keeps diacritics with their letter', () {
      expect(monogramOf('مُحمّد'), 'مُح');
    });

    test('handles one-letter and empty names', () {
      expect(monogramOf('ف'), 'ف');
      expect(monogramOf('   '), '');
    });
  });

  for (final scale in kTextScales) {
    testWidgets('rows with a 40-character name at text scale $scale', (
      tester,
    ) async {
      await pumpGoldenSubject(
        tester,
        Column(
          children: [
            const SectionHeader(title: 'لم يسمّعوا بعد', trailing: '٣'),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SunbulaSpace.gutter,
              ),
              child: Column(
                children: [
                  _row('يوسف سامر', 'آخر مرة: عبس، صفحة ٥٨٥'),
                  const Divider(),
                  _row(_longName, 'آخر مرة: النازعات، يُعاد'),
                  const Divider(),
                  _row('خالد', 'المعلم', emphasized: true),
                ],
              ),
            ),
            const SizedBox(height: SunbulaSpace.md),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                MonogramAvatar('أحمد خالد', large: true),
                SizedBox(width: SunbulaSpace.md),
                MonogramAvatar('أحمد خالد', emphasized: true, large: true),
              ],
            ),
            const SizedBox(height: SunbulaSpace.lg),
          ],
        ),
        textScale: scale,
      );

      await expectLater(
        goldenSubject,
        matchesGoldenFile(
          '$_goldens/monogram_avatar_rows_${scaleTag(scale)}.png',
        ),
      );
    }, tags: 'golden');
  }

  testWidgets('is a 38 pt square, or 44 pt when large', (tester) async {
    await pumpGoldenSubject(
      tester,
      const Column(
        children: [
          MonogramAvatar('يوسف', key: ValueKey('small')),
          MonogramAvatar('يوسف', key: ValueKey('large'), large: true),
        ],
      ),
      textScale: 1.3,
    );

    expect(
      tester.getSize(find.byKey(const ValueKey('small'))),
      const Size(38, 38),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('large'))),
      const Size(44, 44),
    );
  });

  testWidgets('is hidden from screen readers', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpGoldenSubject(tester, const MonogramAvatar('يوسف'), textScale: 1);

    expect(find.bySemanticsLabel('يو'), findsNothing);
    semantics.dispose();
  });
}
