import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/sunbula_text_field.dart';
import 'package:sunbula/core/format/phone_format.dart';

import '../../helpers/golden_harness.dart';

/// Where [part] of the paragraph showing [text] is drawn: its left edge.
double leftOf(WidgetTester tester, String text, String part, {int from = 0}) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  final start = text.indexOf(part, from);
  expect(start, isNot(-1), reason: '"$part" is in the text');
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: start + part.length),
  );
  expect(boxes, isNotEmpty);
  return boxes.map((box) => box.left).reduce((a, b) => a < b ? a : b);
}

Future<void> pumpRtl(WidgetTester tester, Widget child) => tester.pumpWidget(
  sunbulaTestApp(
    Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);

void main() {
  for (final family in [SunbulaType.readex, SunbulaType.kufi]) {
    group('in a right-to-left paragraph in $family', () {
      final style = SunbulaType.body.copyWith(fontFamily: family);

      testWidgets('a Syrian number reads from its first group', (tester) async {
        final text = formatPhone('+963944123456');
        await pumpRtl(tester, Text(text, style: style));

        expect(
          Directionality.of(tester.element(find.text(text))),
          TextDirection.rtl,
        );
        expect(
          leftOf(tester, text, '0944'),
          lessThan(leftOf(tester, text, '123')),
        );
        expect(
          leftOf(tester, text, '123'),
          lessThan(leftOf(tester, text, '456')),
        );
      });

      testWidgets('a foreign number keeps its plus in front', (tester) async {
        final text = formatPhone('+4915112345678');
        await pumpRtl(tester, Text(text, style: style));

        expect(
          leftOf(tester, text, '+'),
          lessThan(leftOf(tester, text, '4915112345678')),
        );
      });

      testWidgets('inside an Arabic sentence it is still one unit, placed '
          'after the words before it', (tester) async {
        final phone = formatPhone('+963944123456');
        final text = 'المعلّم $phone، ٩ طلاب';
        await pumpRtl(tester, Text(text, style: style));

        expect(
          leftOf(tester, text, '0944'),
          lessThan(leftOf(tester, text, '456')),
        );
        // Right to left: the word before the number is to its right, the
        // words after it to its left.
        expect(
          leftOf(tester, text, '456'),
          lessThan(leftOf(tester, text, 'المعلّم')),
        );
        expect(
          leftOf(tester, text, 'طلاب'),
          lessThan(leftOf(tester, text, '0944')),
        );
      });

      testWidgets('without the isolate the groups would run backwards: the '
          'test can tell', (tester) async {
        const text = '0944 123 456';
        await pumpRtl(tester, Text(text, style: style));

        expect(
          leftOf(tester, text, '456'),
          lessThan(leftOf(tester, text, '0944')),
        );
      });
    });
  }

  group('a phone field', () {
    testWidgets('its hint reads left to right, from the field\'s start '
        'edge', (tester) async {
      const hint = '09xx xxx xxx';
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pumpRtl(
        tester,
        SunbulaTextField(
          label: 'رقم الهاتف',
          controller: controller,
          hint: hint,
          ltr: true,
          keyboardType: TextInputType.phone,
        ),
      );

      expect(
        leftOf(tester, hint, '09xx'),
        lessThan(leftOf(tester, hint, 'xxx')),
      );
      expect(
        leftOf(tester, hint, 'xxx'),
        lessThan(leftOf(tester, hint, 'xxx', from: 9)),
      );
      // Still at the start edge of a right-to-left field: the right.
      final field = tester.getRect(find.byType(TextField));
      final hintRect = tester.getRect(find.text(hint));
      expect(hintRect.right, closeTo(field.right, 1));
    });

    testWidgets('typed digits read left to right', (tester) async {
      final controller = TextEditingController(text: '0944 123 456');
      addTearDown(controller.dispose);
      await pumpRtl(
        tester,
        SunbulaTextField(
          label: 'رقم الهاتف',
          controller: controller,
          ltr: true,
          keyboardType: TextInputType.phone,
        ),
      );

      final editable = tester.renderObject<RenderEditable>(
        find.byElementPredicate((e) => e.renderObject is RenderEditable),
      );
      double left(int start, int end) => editable
          .getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: end),
          )
          .first
          .left;
      expect(left(0, 4), lessThan(left(5, 8)));
      expect(left(5, 8), lessThan(left(9, 12)));
    });
  });
}
