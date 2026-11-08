import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/widgets/section_header.dart';

import '../../../helpers/golden_harness.dart';

const _goldens = '../../../goldens';

void main() {
  for (final scale in kTextScales) {
    testWidgets('golden at text scale $scale', (tester) async {
      await pumpGoldenSubject(
        tester,
        const SectionHeader(title: 'لم يسمّعوا بعد', trailing: '٥'),
        textScale: scale,
      );

      await expectLater(
        goldenSubject,
        matchesGoldenFile('$_goldens/section_header_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('the title is announced as a header', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpGoldenSubject(
      tester,
      const SectionHeader(title: 'سمّعوا اليوم'),
      textScale: 1,
    );

    expect(
      tester.getSemantics(find.text('سمّعوا اليوم')),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });
}
