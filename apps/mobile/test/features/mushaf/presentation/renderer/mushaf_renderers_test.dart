import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_page.dart';
import 'package:sunbula/features/mushaf/domain/word_ref.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/fallback_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/glyph_exact_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/mushaf_page_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/mushaf_renderers.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/page_font_loader.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/renderer_config.dart';

import '../../../../helpers/reported_errors.dart';

const Size _pageSize = Size(300, 480);

/// Serves empty bytes at once, for loaders whose fonts the test registers.
class _EmptyBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData(0);
}

const Key _pageKey = ValueKey('page');

Key _other(int line) => ValueKey('other-$line');

/// Pumps [page] drawn by [renderer] in a [_pageSize] page, the surah-name
/// and basmallah lines as keyed placeholders.
Future<void> _pump(
  WidgetTester tester,
  MushafPageRenderer renderer,
  MushafPage page, {
  Map<WordRef, MistakeMark> marks = const {},
  Set<WordRef> previous = const {},
  ValueChanged<WordRef>? onWordTap,
  Size size = _pageSize,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: SizedBox.fromSize(
          key: _pageKey,
          size: size,
          child: Builder(
            builder: (context) => renderer.build(
              context,
              page,
              marks: marks,
              previous: previous,
              onWordTap: onWordTap,
              otherLine: (line) => SizedBox.expand(key: _other(line.number)),
            ),
          ),
        ),
      ),
    ),
  );
}

final Finder _words = find.byWidgetPredicate(
  (w) => w is GestureDetector && w.key is ValueKey<WordRef>,
);

WordRef _refOf(Widget w) => (w.key! as ValueKey<WordRef>).value;

/// The words on the screen grouped into lines by where they sit, top to
/// bottom, each line right to left.
List<List<WordRef>> _drawnLines(WidgetTester tester) {
  final byRow = <double, List<(double, WordRef)>>{};
  for (final element in _words.evaluate()) {
    final center = tester.getCenter(find.byWidget(element.widget));
    byRow.putIfAbsent(center.dy.roundToDouble(), () => []).add((
      center.dx,
      _refOf(element.widget),
    ));
  }
  final rows = byRow.keys.toList()..sort();
  return [
    for (final y in rows)
      [
        for (final (_, ref) in byRow[y]!..sort((a, b) => b.$1.compareTo(a.$1)))
          ref,
      ],
  ];
}

List<List<WordRef>> _ayahLines(MushafPage page) => [
  for (final line in page.lines)
    if (line.words.isNotEmpty) [for (final w in line.words) w.ref],
];

void main() {
  late AssetMushafRepository mushaf;
  final fonts = PageFontLoader();
  final glyph = GlyphExactRenderer(fonts, fallback: const FallbackRenderer());
  const fallback = FallbackRenderer();

  setUpAll(() async {
    mushaf = await AssetMushafRepository.load();
    // Loaded outside the tests' fake clock, so each page draws at once.
    for (final page in [1, 2, 50, 582, 604]) {
      await fonts.load(page);
    }
  });

  testWidgets('glyph renderer lays out 15 lines on page 50', (tester) async {
    final page = await mushaf.page(50);
    await _pump(tester, glyph, page);

    expect(page.lines, hasLength(15));
    final top = tester.getTopLeft(find.byKey(_pageKey)).dy;
    final slot = _pageSize.height / 15;
    for (final line in page.lines) {
      final finder = line.words.isEmpty
          ? find.byKey(_other(line.number))
          : find.byKey(ValueKey<WordRef>(line.words.first.ref));
      expect(
        tester.getCenter(finder).dy,
        moreOrLessEquals(top + (line.number - 0.5) * slot, epsilon: 0.01),
        reason: 'line ${line.number} sits in its own fifteenth of the page',
      );
    }
    expect(_drawnLines(tester), _ayahLines(page));

    final families = tester
        .widgetList<Text>(
          find.descendant(of: _words, matching: find.byType(Text)),
        )
        .map((t) => t.style?.fontFamily)
        .toSet();
    expect(families, {'QCF_P050'});
  });

  testWidgets('a justified line spans the page; a centered one does not', (
    tester,
  ) async {
    final page = await mushaf.page(582);
    await _pump(tester, glyph, page);
    final left = tester.getTopLeft(find.byKey(_pageKey)).dx;
    final right = left + _pageSize.width;

    // A justified line that opens and closes on a word, not an ayah end.
    final justified = page.lines.firstWhere(
      (l) =>
          l.words.isNotEmpty &&
          !l.centered &&
          l.ayahEnds.every((e) => e.after > 0 && e.after < l.words.length),
    );
    expect(
      tester.getTopRight(find.byKey(ValueKey(justified.words.first.ref))).dx,
      moreOrLessEquals(right, epsilon: 0.01),
    );
    expect(
      tester.getTopLeft(find.byKey(ValueKey(justified.words.last.ref))).dx,
      moreOrLessEquals(left, epsilon: 0.01),
    );

    final first = await mushaf.page(1);
    await _pump(tester, glyph, first);
    final centered = first.lines.firstWhere((l) => l.words.isNotEmpty);
    expect(centered.centered, isTrue);
    // The line's ink, its ayah end included.
    final row = find.ancestor(
      of: find.byKey(ValueKey(centered.words.first.ref)),
      matching: find.byType(Row),
    );
    final pieces = find
        .descendant(of: row, matching: find.byType(Text))
        .evaluate()
        .map((e) => tester.getRect(find.byWidget(e.widget)));
    final lineRight = pieces.map((r) => r.right).reduce(math.max);
    final lineLeft = pieces.map((r) => r.left).reduce(math.min);
    expect(lineRight, lessThan(right - 1));
    expect(
      (lineLeft - left) - (right - lineRight),
      moreOrLessEquals(0, epsilon: 0.5),
      reason: 'as much room either side',
    );
  });

  testWidgets('pages 1 and 2 are centered on the page', (tester) async {
    final page = await mushaf.page(1);
    await _pump(tester, glyph, page);
    final top = tester.getTopLeft(find.byKey(_pageKey)).dy;
    final slot = _pageSize.height / 15;
    // 8 of 15 slots, with 3.5 empty slots above.
    expect(
      tester.getCenter(find.byKey(_other(1))).dy,
      moreOrLessEquals(top + 3.5 * slot + slot / 2, epsilon: 0.01),
    );
  });

  testWidgets('tapping a word reports its WordRef', (tester) async {
    final page = await mushaf.page(50);
    final tapped = <WordRef>[];
    await _pump(tester, glyph, page, onWordTap: tapped.add);

    final word = page.lines[6].words[2].ref;
    await tester.tap(find.byKey(ValueKey(word)));
    expect(tapped, [word]);
  });

  testWidgets('marked word shows its color', (tester) async {
    final page = await mushaf.page(582);
    final forgot = page.lines[3].words[1].ref;
    final diacritics = page.lines[5].words[0].ref;
    await _pump(
      tester,
      glyph,
      page,
      marks: {
        forgot: const MistakeMark(MistakeType.forgot),
        diacritics: const MistakeMark(MistakeType.diacritics),
      },
    );

    BoxDecoration? decorationOf(WordRef ref) {
      final boxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byKey(ValueKey(ref)),
          matching: find.byType(DecoratedBox),
        ),
      );
      return boxes.isEmpty ? null : boxes.single.decoration as BoxDecoration;
    }

    final red = decorationOf(forgot)!;
    expect(red.color, SunbulaMistakeColors.forgotSoft);
    expect((red.border! as Border).bottom.color, SunbulaMistakeColors.forgot);
    final amber = decorationOf(diacritics)!;
    expect(amber.color, SunbulaMistakeColors.diacriticsSoft);
    expect(
      (amber.border! as Border).bottom.color,
      SunbulaMistakeColors.diacritics,
    );
    expect(decorationOf(page.lines[3].words[0].ref), isNull);
  });

  testWidgets('last time\'s mistakes are underlined unless marked now', (
    tester,
  ) async {
    final page = await mushaf.page(582);
    final before = page.lines[3].words[1].ref;
    final again = page.lines[4].words[0].ref;
    final clean = page.lines[4].words[1].ref;
    await _pump(
      tester,
      glyph,
      page,
      marks: {again: const MistakeMark(MistakeType.forgot)},
      previous: {before, again},
    );

    Finder dashed(WordRef ref) => find.descendant(
      of: find.byKey(ValueKey(ref)),
      matching: find.byKey(const ValueKey('previous-mistake')),
    );
    expect(dashed(before), findsOneWidget);
    expect(dashed(again), findsNothing, reason: 'the new mark shows instead');
    expect(dashed(clean), findsNothing);
  });

  for (final number in [1, 2, 582, 604]) {
    testWidgets('fallback renderer shows the same words per line as glyph '
        'renderer for page $number', (tester) async {
      final page = await mushaf.page(number);
      await _pump(tester, glyph, page);
      final glyphLines = _drawnLines(tester);
      await _pump(tester, fallback, page);
      final fallbackLines = _drawnLines(tester);

      expect(glyphLines, _ayahLines(page));
      expect(fallbackLines, glyphLines);
      final families = tester
          .widgetList<Text>(
            find.descendant(of: _words, matching: find.byType(Text)),
          )
          .map((t) => t.style?.fontFamily)
          .toSet();
      expect(families, {SunbulaType.uthmanicHafs});
    });
  }

  testWidgets('the glyph page stays blank until its font is loaded', (
    tester,
  ) async {
    final page = await mushaf.page(582);
    final registration = Completer<void>();
    final slow = GlyphExactRenderer(
      PageFontLoader(
        bundle: _EmptyBundle(),
        register: (_, _) => registration.future,
      ),
      fallback: fallback,
    );
    await _pump(tester, slow, page);
    expect(_words, findsNothing);

    registration.complete();
    await tester.idle();
    await tester.pump();
    expect(_drawnLines(tester), _ayahLines(page));
  });

  testWidgets('a page whose font fails is reported and drawn in HAFS', (
    tester,
  ) async {
    final reported = captureReportedErrors();
    final page = await mushaf.page(582);
    final broken = GlyphExactRenderer(
      PageFontLoader(
        bundle: _EmptyBundle(),
        register: (_, _) => Future.error(StateError('font missing')),
      ),
      fallback: fallback,
    );
    await _pump(tester, broken, page);
    await tester.pump();

    expect(_drawnLines(tester), _ayahLines(page));
    final families = tester
        .widgetList<Text>(
          find.descendant(of: _words, matching: find.byType(Text)),
        )
        .map((t) => t.style?.fontFamily)
        .toSet();
    expect(families, {SunbulaType.uthmanicHafs});
    expect(reported.map((e) => e.exception), contains(isA<StateError>()));
  });

  testWidgets('a screen reader reads each glyph word as its text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final page = await mushaf.page(50);
    await _pump(tester, glyph, page, onWordTap: (_) {});

    final word = page.lines[6].words[2];
    expect(find.bySemanticsLabel(word.text), findsWidgets);
    expect(
      tester.getSemantics(find.byKey(ValueKey(word.ref))),
      matchesSemantics(label: word.text, isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('the page asks for its own font before its neighbours', (
    tester,
  ) async {
    final asked = <String>[];
    final fonts = PageFontLoader(
      bundle: _EmptyBundle(),
      register: (family, _) async => asked.add(family),
    );
    await _pump(
      tester,
      GlyphExactRenderer(fonts, fallback: fallback),
      await mushaf.page(582),
    );
    expect(asked.first, 'QCF_P582');
    expect(asked, unorderedEquals(['QCF_P581', 'QCF_P582', 'QCF_P583']));
  });

  for (final size in const [Size(200, 480), Size(900, 360)]) {
    testWidgets('page 582 fits a ${size.width}x${size.height} page in both '
        'renderers', (tester) async {
      final page = await mushaf.page(582);
      for (final renderer in [glyph, fallback]) {
        await _pump(tester, renderer, page, size: size);
        expect(tester.takeException(), isNull);
        expect(_drawnLines(tester), _ayahLines(page));
      }
    });
  }

  test('renderer kind switch via dart-define', () {
    expect(
      mushafRendererFor(MushafRendererKind.glyphExact, fonts: fonts),
      isA<GlyphExactRenderer>(),
    );
    expect(
      mushafRendererFor(MushafRendererKind.fallback, fonts: fonts),
      isA<FallbackRenderer>(),
    );
    expect(
      mushafRendererFor(MushafRendererKind.fromEnvironment(), fonts: fonts),
      isA<GlyphExactRenderer>(),
      reason: 'the glyph-exact renderer without MUSHAF_RENDERER',
    );
  });
}
