import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/motion/animated_text_style.dart';
import 'package:sunbula/core/design/motion/count_up.dart';
import 'package:sunbula/core/design/motion/entrance.dart';
import 'package:sunbula/core/design/motion/fade_indexed_stack.dart';
import 'package:sunbula/core/design/motion/press_scale.dart';
import 'package:sunbula/core/design/motion/sunbula_animated_size.dart';
import 'package:sunbula/core/design/motion/sunbula_motion.dart';
import 'package:sunbula/core/design/motion/sunbula_page_route.dart';
import 'package:sunbula/core/design/motion/sunbula_reveal.dart';
import 'package:sunbula/core/design/motion/sunbula_switcher.dart';
import 'package:sunbula/core/design/feedback/field_error.dart';
import 'package:sunbula/core/design/theme.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/format/arabic_format.dart';

import '../../../helpers/golden_harness.dart';

/// [child] right-to-left under the app's theme, with or without reduced
/// motion.
Widget host(Widget child, {bool reduced = false}) => MaterialApp(
  theme: sunbulaTheme(),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduced),
    child: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: child),
    ),
  ),
);

/// The opacity [finder] is drawn with through the fades above it.
double fadeOf(WidgetTester tester, Finder finder) {
  var opacity = 1.0;
  for (final fade in tester.widgetList<FadeTransition>(
    find.ancestor(of: finder, matching: find.byType(FadeTransition)),
  )) {
    opacity *= fade.opacity.value;
  }
  return opacity;
}

double opacityOf(WidgetTester tester, Finder finder) => tester
    .widget<Opacity>(
      find.ancestor(of: finder, matching: find.byType(Opacity)).first,
    )
    .opacity;

/// A counter that keeps its count while it stays in the tree.
class Counter extends StatefulWidget {
  const Counter(this.name, {super.key});

  final String name;

  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  int count = 0;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => count++),
    child: Text('${widget.name} $count'),
  );
}

void main() {
  test('the tokens stay quick: 150 to 350 ms, the stagger under 400', () {
    for (final duration in [
      SunbulaMotion.fast,
      SunbulaMotion.base,
      SunbulaMotion.slow,
    ]) {
      expect(duration.inMilliseconds, inInclusiveRange(150, 350));
    }
    expect(SunbulaMotion.staggerTotal.inMilliseconds, lessThan(400));
    expect(SunbulaMotion.staggerCount, 8);
  });

  group('SunbulaSwitcher', () {
    Widget switcher(String text, {bool reduced = false, Object? key}) => host(
      SunbulaSwitcher(child: Text(text, key: ValueKey(key ?? text))),
      reduced: reduced,
    );

    testWidgets('cross-fades to a child with another key', (tester) async {
      await tester.pumpWidget(switcher('one'));
      await tester.pumpWidget(switcher('two'));
      await tester.pump(SunbulaMotion.base ~/ 2);

      expect(find.text('one'), findsOneWidget);
      expect(find.text('two'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('one'), findsNothing);
      expect(find.text('two'), findsOneWidget);
    });

    testWidgets('a rebuild of the same child moves nothing', (tester) async {
      await tester.pumpWidget(switcher('one', key: 'same'));
      await tester.pumpWidget(switcher('two', key: 'same'));

      expect(find.text('one'), findsNothing);
      expect(find.text('two'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('with reduced motion the child is replaced at once', (
      tester,
    ) async {
      await tester.pumpWidget(switcher('one', reduced: true));
      await tester.pumpWidget(switcher('two', reduced: true));
      await tester.pump();

      expect(find.text('one'), findsNothing);
      expect(find.text('two'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('the child that leaves takes no taps, and keeps its state '
        'while it fades', (tester) async {
      Widget screen(Widget child) => host(SunbulaSwitcher(child: child));
      await tester.pumpWidget(screen(const Counter('one', key: ValueKey(1))));
      await tester.tap(find.text('one 0'));
      await tester.pump();
      expect(find.text('one 1'), findsOneWidget);

      await tester.pumpWidget(screen(const SizedBox(key: ValueKey(2))));
      await tester.pump(SunbulaMotion.base ~/ 2);
      expect(find.text('one 1'), findsOneWidget, reason: 'not built again');

      await tester.tap(find.text('one 1'), warnIfMissed: false);
      await tester.pump();
      expect(find.text('one 1'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.byType(Counter), findsNothing);
    });

    testWidgets('both children get the switcher\'s own constraints', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 200,
            height: 100,
            child: SunbulaSwitcher(
              child: ColoredBox(color: SunbulaColors.leaf),
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(ColoredBox).last),
        const Size(200, 100),
      );
    });
  });

  group('SunbulaReveal', () {
    /// The reveal over a line below it, to see the room it takes.
    Widget reveal(String? text, {bool reduced = false}) => host(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SunbulaReveal(
            child: text == null
                ? null
                : SizedBox(height: 40, child: Text(text)),
          ),
          const Text('below'),
        ],
      ),
      reduced: reduced,
    );

    double below(WidgetTester tester) =>
        tester.getTopLeft(find.text('below')).dy;

    testWidgets('makes room and fades in, then out and closes', (tester) async {
      await tester.pumpWidget(reveal(null));
      final closed = below(tester);

      await tester.pumpWidget(reveal('pill'));
      await tester.pump(SunbulaMotion.base ~/ 2);
      expect(find.text('pill'), findsOneWidget);
      expect(below(tester), inExclusiveRange(closed, closed + 40));
      expect(fadeOf(tester, find.text('pill')), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(below(tester), closed + 40);

      await tester.pumpWidget(reveal(null));
      await tester.pump(SunbulaMotion.base ~/ 2);
      // Still there while it fades, the room closing.
      expect(find.text('pill'), findsOneWidget);
      expect(below(tester), inExclusiveRange(closed, closed + 40));
      await tester.pumpAndSettle();
      expect(find.text('pill'), findsNothing);
      expect(below(tester), closed);
    });

    testWidgets('clips only while the room changes, so a shadow shows at '
        'rest', (tester) async {
      Clip clip() => tester
          .widget<ClipRect>(
            find
                .ancestor(
                  of: find.text('pill'),
                  matching: find.byType(ClipRect),
                )
                .first,
          )
          .clipBehavior;
      await tester.pumpWidget(reveal(null));
      await tester.pumpWidget(reveal('pill'));
      await tester.pump(SunbulaMotion.base ~/ 2);
      expect(clip(), Clip.hardEdge);
      await tester.pumpAndSettle();
      expect(clip(), Clip.none);
    });

    testWidgets('what shows from the start is in place at once', (
      tester,
    ) async {
      await tester.pumpWidget(reveal('pill'));
      expect(tester.hasRunningAnimations, isFalse);
      expect(fadeOf(tester, find.text('pill')), 1);
    });

    testWidgets('new values of the same piece show in place', (tester) async {
      await tester.pumpWidget(reveal('one'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(reveal('two'));

      expect(find.text('one'), findsNothing);
      expect(find.text('two'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('with reduced motion it simply appears and goes', (
      tester,
    ) async {
      await tester.pumpWidget(reveal(null, reduced: true));
      final closed = below(tester);

      await tester.pumpWidget(reveal('pill', reduced: true));
      await tester.pump();
      expect(below(tester), closed + 40);
      expect(tester.hasRunningAnimations, isFalse);

      await tester.pumpWidget(reveal(null, reduced: true));
      await tester.pump();
      expect(find.text('pill'), findsNothing);
      expect(below(tester), closed);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a field\'s message comes and goes the same way', (
      tester,
    ) async {
      await tester.pumpWidget(host(const FieldErrorSlot(null)));
      expect(find.byType(FieldErrorMessage), findsNothing);

      await tester.pumpWidget(host(const FieldErrorSlot('رقم غير صحيح')));
      await tester.pump(SunbulaMotion.base ~/ 2);
      expect(fadeOf(tester, find.text('رقم غير صحيح')), inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(fadeOf(tester, find.text('رقم غير صحيح')), 1);

      await tester.pumpWidget(host(const FieldErrorSlot(null)));
      await tester.pumpAndSettle();
      expect(find.byType(FieldErrorMessage), findsNothing);
    });
  });

  group('SunbulaAnimatedSize', () {
    Widget sized(double height, {bool reduced = false}) => host(
      Column(
        children: [
          SunbulaAnimatedSize(child: SizedBox(height: height, width: 10)),
          const Text('below'),
        ],
      ),
      reduced: reduced,
    );

    testWidgets('gives room smoothly', (tester) async {
      await tester.pumpWidget(sized(0));
      final top = tester.getTopLeft(find.text('below')).dy;
      await tester.pumpWidget(sized(40));
      await tester.pump();
      await tester.pump(SunbulaMotion.base ~/ 2);
      expect(
        tester.getTopLeft(find.text('below')).dy,
        inExclusiveRange(top, top + 40),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('below')).dy, top + 40);
    });

    testWidgets('with reduced motion the room simply changes', (tester) async {
      await tester.pumpWidget(sized(0, reduced: true));
      final top = tester.getTopLeft(find.text('below')).dy;
      await tester.pumpWidget(sized(40, reduced: true));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.text('below')).dy, top + 40);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('StateSwitcher', () {
    testWidgets('fades and plays the entrance only when the kind changes', (
      tester,
    ) async {
      Widget screen(String kind, String text) => host(
        StateSwitcher(
          kind: kind,
          entrance: kind == 'ready',
          child: EntranceItem(index: 0, child: Text(text)),
        ),
      );
      await tester.pumpWidget(screen('loading', 'wait'));
      await tester.pumpWidget(screen('ready', 'first'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(opacityOf(tester, find.text('first')), lessThan(1));
      await tester.pumpAndSettle();

      // New data of the same kind: no fade, no entrance.
      await tester.pumpWidget(screen('ready', 'second'));
      expect(find.text('first'), findsNothing);
      expect(find.text('second'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('the entrance', () {
    Widget list(int count, {bool reduced = false, bool late = false}) => host(
      EntranceScope(
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (var i = 0; i < count; i++)
                EntranceItem(
                  key: ValueKey(i),
                  index: i,
                  fadeWhenLate: late,
                  child: Text('row $i'),
                ),
            ],
          ),
        ),
      ),
      reduced: reduced,
    );

    testWidgets('the rows arrive one after the other, the first ones '
        'first', (tester) async {
      await tester.pumpWidget(list(12));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final first = opacityOf(tester, find.text('row 0'));
      final fourth = opacityOf(tester, find.text('row 3'));
      final eighth = opacityOf(tester, find.text('row 7'));
      expect(first, greaterThan(fourth));
      expect(fourth, greaterThan(eighth));
      // Past the cap, the rows arrive together with the eighth.
      expect(opacityOf(tester, find.text('row 11')), eighth);
    });

    testWidgets('a long list is in place within the stagger\'s total', (
      tester,
    ) async {
      await tester.pumpWidget(list(40));
      // The clock starts with the first frame after the one that built it.
      await tester.pump();
      await tester.pump(
        SunbulaMotion.staggerTotal + const Duration(milliseconds: 1),
      );

      expect(tester.hasRunningAnimations, isFalse);
      expect(opacityOf(tester, find.text('row 0')), 1);
      expect(opacityOf(tester, find.text('row 39')), 1);
    });

    testWidgets('it does not replay on a rebuild, and a row added later '
        'shows at once', (tester) async {
      await tester.pumpWidget(list(3));
      await tester.pumpAndSettle();

      await tester.pumpWidget(list(4));

      expect(tester.hasRunningAnimations, isFalse);
      expect(find.text('row 3'), findsOneWidget);
      expect(
        find.ancestor(of: find.text('row 3'), matching: find.byType(Opacity)),
        findsNothing,
      );
    });

    testWidgets('a late row may fade in by itself, without moving', (
      tester,
    ) async {
      await tester.pumpWidget(list(3, late: true));
      await tester.pumpAndSettle();

      await tester.pumpWidget(list(4, late: true));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(opacityOf(tester, find.text('row 3')), lessThan(1));
      expect(opacityOf(tester, find.text('row 0')), 1);
      await tester.pumpAndSettle();
      expect(opacityOf(tester, find.text('row 3')), 1);
    });

    testWidgets('with reduced motion every row is in place at once', (
      tester,
    ) async {
      await tester.pumpWidget(list(12, reduced: true));

      expect(tester.hasRunningAnimations, isFalse);
      expect(find.byType(Opacity), findsNothing);
    });

    testWidgets('without a scope a row is just its child', (tester) async {
      await tester.pumpWidget(
        host(const EntranceItem(index: 0, child: Text('alone'))),
      );

      expect(find.byType(Opacity), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('CountUp', () {
    Widget tile(int value, {bool reduced = false}) => host(
      CountUp(value: value, format: formatInt),
      reduced: reduced,
    );

    testWidgets('counts from zero to the value, in Arabic numerals', (
      tester,
    ) async {
      await tester.pumpWidget(tile(12));
      expect(find.text('٠'), findsOneWidget);

      await tester.pump(SunbulaMotion.slow ~/ 3);
      expect(find.text('١٢'), findsNothing);

      await tester.pumpAndSettle();
      expect(find.text('١٢'), findsOneWidget);
    });

    testWidgets('a new value is counted to from the old one', (tester) async {
      await tester.pumpWidget(tile(12));
      await tester.pumpAndSettle();

      await tester.pumpWidget(tile(20));
      await tester.pump(const Duration(milliseconds: 1));
      final shown = tester.widget<Text>(find.byType(Text)).data!;
      expect(shown, isNot('٠'));

      await tester.pumpAndSettle();
      expect(find.text('٢٠'), findsOneWidget);
    });

    testWidgets('screen readers hear the final value from the start', (
      tester,
    ) async {
      await tester.pumpWidget(tile(12));

      expect(find.bySemanticsLabel('١٢'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('with reduced motion the value shows at once', (tester) async {
      await tester.pumpWidget(tile(12, reduced: true));
      await tester.pump();

      expect(find.text('١٢'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('PressScale', () {
    double scaleOf(WidgetTester tester) =>
        tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

    Widget pressable({bool reduced = false, bool enabled = true}) => host(
      Center(
        child: PressScale(
          enabled: enabled,
          child: const SizedBox(width: 100, height: 48, child: Text('اضغط')),
        ),
      ),
      reduced: reduced,
    );

    testWidgets('shrinks under the finger and springs back', (tester) async {
      await tester.pumpWidget(pressable());
      expect(scaleOf(tester), 1);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('اضغط')),
      );
      await tester.pump();
      expect(scaleOf(tester), SunbulaMotion.pressedScale);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(scaleOf(tester), 1);
    });

    testWidgets('a cancelled press springs back too', (tester) async {
      await tester.pumpWidget(pressable());
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('اضغط')),
      );
      await tester.pump();

      await gesture.cancel();
      await tester.pumpAndSettle();
      expect(scaleOf(tester), 1);
    });

    testWidgets('does not move while disabled, or with reduced motion', (
      tester,
    ) async {
      for (final widget in [
        pressable(enabled: false),
        pressable(reduced: true),
      ]) {
        await tester.pumpWidget(widget);
        final gesture = await tester.startGesture(
          tester.getCenter(find.text('اضغط')),
        );
        await tester.pump();
        expect(scaleOf(tester), 1);
        await gesture.up();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('the button under it still takes the tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          Center(
            child: PressScale(
              child: TextButton(
                onPressed: () => taps++,
                child: const Text('اضغط'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('اضغط'));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });
  });

  group('FadeIndexedStack', () {
    Widget stack(int index, {bool reduced = false}) => host(
      FadeIndexedStack(
        index: index,
        children: const [Counter('a'), Counter('b'), Counter('c')],
      ),
      reduced: reduced,
    );

    testWidgets('shows only the child at the index', (tester) async {
      await tester.pumpWidget(stack(1));

      expect(find.text('b 0'), findsOneWidget);
      expect(find.text('a 0'), findsNothing);
      expect(find.text('a 0', skipOffstage: false), findsOneWidget);
    });

    testWidgets('cross-fades, and the child that leaves takes no taps', (
      tester,
    ) async {
      await tester.pumpWidget(stack(0));
      await tester.pumpWidget(stack(1));
      await tester.pump(SunbulaMotion.base ~/ 2);

      expect(find.text('a 0'), findsOneWidget);
      expect(find.text('b 0'), findsOneWidget);
      await tester.tap(find.text('a 0'), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.text('a 0'), findsNothing);
      expect(find.text('a 1', skipOffstage: false), findsNothing);
      expect(find.text('b 1'), findsOneWidget, reason: 'the tap went to b');
    });

    testWidgets('every child keeps its state across switches', (tester) async {
      await tester.pumpWidget(stack(0));
      await tester.tap(find.text('a 0'));
      await tester.pumpWidget(stack(2));
      await tester.pumpAndSettle();
      await tester.tap(find.text('c 0'));

      await tester.pumpWidget(stack(0));
      await tester.pumpAndSettle();

      expect(find.text('a 1'), findsOneWidget);
      expect(find.text('c 1', skipOffstage: false), findsOneWidget);
    });

    testWidgets('a switch in the middle of a fade lands on the last index', (
      tester,
    ) async {
      await tester.pumpWidget(stack(0));
      await tester.pumpWidget(stack(1));
      await tester.pump(SunbulaMotion.base ~/ 2);
      await tester.pumpWidget(stack(2));
      await tester.pumpAndSettle();

      expect(find.text('c 0'), findsOneWidget);
      expect(find.text('a 0'), findsNothing);
      expect(find.text('b 0'), findsNothing);
    });

    testWidgets('with reduced motion the children swap at once', (
      tester,
    ) async {
      await tester.pumpWidget(stack(0, reduced: true));
      await tester.pumpWidget(stack(1, reduced: true));

      expect(find.text('a 0'), findsNothing);
      expect(find.text('b 0'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  group('AnimatedTextStyle', () {
    testWidgets('at rest the text has the style a Text would have', (
      tester,
    ) async {
      const style = TextStyle(color: SunbulaColors.night, fontSize: 12);
      await tester.pumpWidget(
        host(
          const Column(
            children: [
              AnimatedTextStyle(style: style, child: Text('one')),
              Text('two', style: style),
            ],
          ),
        ),
      );

      TextStyle? styleOf(String text) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(text),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style;
      expect(styleOf('one'), styleOf('two'));
    });
  });

  group('the page transition', () {
    /// Pushes a second page in the app as it runs: Arabic, right to left.
    Future<void> push(WidgetTester tester, {bool reduced = false}) async {
      if (reduced) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(tester.platformDispatcher.clearAllTestValues);
      }
      await tester.pumpWidget(
        sunbulaTestApp(const Scaffold(body: Text('first'))),
      );
      Navigator.of(tester.element(find.text('first'))).push<void>(
        SunbulaPageRoute(builder: (_) => const Scaffold(body: Text('second'))),
      );
      // The frame that builds the page, then the one that starts its clock.
      await tester.pump();
      await tester.pump();
    }

    testWidgets('the new page fades in from the left in right-to-left', (
      tester,
    ) async {
      await push(tester);
      await tester.pump(const Duration(milliseconds: 40));

      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('second'),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, inExclusiveRange(0, 1));
      final midway = tester.getTopLeft(find.text('second')).dx;

      await tester.pumpAndSettle();
      final settled = tester.getTopLeft(find.text('second')).dx;
      expect(midway, lessThan(settled));
      expect(find.text('first'), findsNothing);
    });

    testWidgets('it takes the token\'s time', (tester) async {
      await push(tester);
      await tester.pump(SunbulaMotion.slow - const Duration(milliseconds: 1));
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pump(const Duration(milliseconds: 2));

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('with reduced motion the page is in place at once', (
      tester,
    ) async {
      await push(tester, reduced: true);
      final first = tester.getTopLeft(find.text('second'));
      expect(
        find.ancestor(
          of: find.text('second'),
          matching: find.byType(SlideTransition),
        ),
        findsNothing,
      );

      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('second')), first);
    });

    testWidgets('on iOS the pages keep the system slide and its back swipe', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await push(tester);
      await tester.pumpAndSettle();
      expect(find.text('second'), findsOneWidget);

      // A drag from the leading edge (the right, in right-to-left) pops.
      final width = tester.getSize(find.byType(MaterialApp)).width;
      await tester.dragFrom(Offset(width - 2, 200), Offset(-width * 0.8, 0));
      await tester.pumpAndSettle();

      expect(find.text('second'), findsNothing);
      expect(find.text('first'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    test('the theme uses it on every platform', () {
      final theme = sunbulaTheme().pageTransitionsTheme;
      for (final platform in TargetPlatform.values) {
        expect(
          theme.builders[platform],
          isA<SunbulaPageTransitionsBuilder>(),
          reason: platform.name,
        );
      }
    });
  });
}
