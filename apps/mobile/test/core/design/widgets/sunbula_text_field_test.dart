import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/sunbula_text_field.dart';

import '../../../helpers/golden_harness.dart';

void main() {
  BoxDecoration boxOf(WidgetTester tester) =>
      tester
              .widget<AnimatedContainer>(find.byType(AnimatedContainer))
              .decoration!
          as BoxDecoration;

  testWidgets('turns white with an emerald ring while focused', (tester) async {
    await pumpGoldenSubject(
      tester,
      SunbulaTextField(
        label: 'رقم الهاتف',
        controller: TextEditingController(),
      ),
      textScale: 1,
    );
    expect(boxOf(tester).color, SunbulaColors.ivory);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    expect(boxOf(tester).color, SunbulaColors.surface);
    expect(boxOf(tester).boxShadow, SunbulaShadows.focusRing);
  });

  testWidgets('an ltr field keeps numbers left to right, aligned right', (
    tester,
  ) async {
    await pumpGoldenSubject(
      tester,
      SunbulaTextField(
        label: 'رقم الهاتف',
        controller: TextEditingController(),
        ltr: true,
      ),
      textScale: 1,
    );

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.textDirection, TextDirection.ltr);
    expect(field.textAlign, TextAlign.right);
  });

  testWidgets('is announced with its label', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpGoldenSubject(
      tester,
      SunbulaTextField(
        label: 'كلمة المرور',
        controller: TextEditingController(),
      ),
      textScale: 1,
    );

    expect(find.bySemanticsLabel(RegExp('كلمة المرور')), findsWidgets);
    semantics.dispose();
  });
}
