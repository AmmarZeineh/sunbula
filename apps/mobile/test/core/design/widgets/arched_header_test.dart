import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/arched_header.dart';
import 'package:sunbula/core/design/widgets/offline_pill.dart';

import '../../../helpers/golden_harness.dart';

const _goldens = '../../../goldens';

Widget _menuButton() => Container(
  width: 36,
  height: 36,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(SunbulaRadius.tile),
    border: Border.all(color: SunbulaColors.goldPale.withValues(alpha: 0.35)),
  ),
  child: const Icon(Icons.menu, size: 18, color: SunbulaColors.goldPale),
);

void main() {
  for (final scale in kTextScales) {
    testWidgets('golden at text scale $scale', (tester) async {
      await pumpGoldenSubject(
        tester,
        ArchedHeader(
          title: 'حلقة الفجر',
          subtitle: 'الثلاثاء، ١٠ نوفمبر',
          trailing: _menuButton(),
          children: const [OfflinePill(unsentCount: 0, online: false)],
        ),
        textScale: scale,
      );

      await expectLater(
        goldenSubject,
        matchesGoldenFile('$_goldens/arched_header_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');

    testWidgets('a 40-character title wraps at text scale $scale', (
      tester,
    ) async {
      await pumpGoldenSubject(
        tester,
        ArchedHeader(
          title: 'حلقة عبد الرحمن بن محمد بن عبد الله آل سعيد',
          trailing: _menuButton(),
        ),
        textScale: scale,
      );

      await expectLater(
        goldenSubject,
        matchesGoldenFile(
          '$_goldens/arched_header_long_title_${scaleTag(scale)}.png',
        ),
      );
    }, tags: 'golden');
  }

  testWidgets('the lower edge is an elliptical arch', (tester) async {
    await pumpGoldenSubject(
      tester,
      const ArchedHeader(title: 'حلقة الفجر'),
      textScale: 1,
    );

    final clip = tester.renderObject<RenderClipPath>(
      find.descendant(
        of: find.byType(ArchedHeader),
        matching: find.byType(ClipPath),
      ),
    );
    final size = clip.size;
    final path = clip.clipper!.getClip(size);

    expect(path.contains(Offset(size.width / 2, size.height - 1)), isTrue);
    expect(path.contains(Offset(1, size.height - 1)), isFalse);
    expect(path.contains(Offset(size.width - 1, size.height - 1)), isFalse);
    expect(path.contains(const Offset(1, 1)), isTrue);
  });

  testWidgets('the title is announced as a header', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpGoldenSubject(
      tester,
      const ArchedHeader(title: 'حلقة الفجر', subtitle: 'الثلاثاء'),
      textScale: 1,
    );

    expect(
      tester.getSemantics(find.text('حلقة الفجر')),
      isSemantics(isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('starts below the status bar', (tester) async {
    await pumpPhone(
      tester,
      const Align(
        alignment: Alignment.topCenter,
        child: ArchedHeader(title: 'حلقة الفجر'),
      ),
      textScale: 1,
      topInset: 44,
    );

    expect(tester.getTopLeft(find.text('حلقة الفجر')).dy, greaterThan(44));
  });

  test('the pattern painter never needs a repaint', () {
    const painter = ArchedHeaderPatternPainter();

    expect(painter.shouldRepaint(const ArchedHeaderPatternPainter()), isFalse);
  });
}
