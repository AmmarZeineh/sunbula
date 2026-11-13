import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/navigation/open_once.dart';
import 'package:sunbula/core/design/widgets/sheet_chrome.dart';

import '../../../helpers/golden_harness.dart';

class _Second extends StatelessWidget {
  const _Second();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        const Text('second page'),
        TextButton(
          onPressed: () => pushPage<void>(
            context,
            (_) => const Scaffold(body: Text('third page')),
          ),
          child: const Text('open third'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop('result'),
          child: const Text('close'),
        ),
      ],
    ),
  );
}

/// Presses the button labelled [label] the way a second tap that is already
/// on its way does: its handler runs with no frame in between. (A plain
/// `tester.tap` cannot show it: between a push and the next frame the
/// navigator swallows pointers, which covers a page pushed at once but not
/// one that is opened a moment later.)
void press(WidgetTester tester, String label) => tester
    .widget<TextButton>(find.widgetWithText(TextButton, label))
    .onPressed!();

void main() {
  final results = <Object?>[];
  setUp(results.clear);

  Future<void> pumpHome(WidgetTester tester) => tester.pumpWidget(
    sunbulaTestApp(
      Builder(
        builder: (context) => Scaffold(
          body: Column(
            children: [
              TextButton(
                onPressed: () async => results.add(
                  await pushPage<String>(context, (_) => const _Second()),
                ),
                child: const Text('open page'),
              ),
              TextButton(
                onPressed: () => showSunbulaSheet<void>(
                  context,
                  builder: (_) => const SizedBox(
                    height: 120,
                    child: Center(child: Text('the sheet')),
                  ),
                ),
                child: const Text('open sheet'),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  testWidgets('a double tap opens one page', (tester) async {
    await pumpHome(tester);

    press(tester, 'open page');
    press(tester, 'open page');
    await tester.pumpAndSettle();
    expect(find.text('second page'), findsOneWidget);

    // One route above the home: closing it once is back home.
    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(find.text('second page'), findsNothing);
    expect(find.text('open page'), findsOneWidget);
    // The dropped tap completed with nothing, the real one with the result.
    expect(results, unorderedEquals([null, 'result']));
  });

  testWidgets('a double tap opens one sheet', (tester) async {
    await pumpHome(tester);

    press(tester, 'open sheet');
    press(tester, 'open sheet');
    await tester.pumpAndSettle();
    expect(find.text('the sheet'), findsOneWidget);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.text('the sheet'), findsNothing);
    expect(find.text('open sheet'), findsOneWidget);
  });

  testWidgets('the same button opens again once the page is closed', (
    tester,
  ) async {
    await pumpHome(tester);

    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('open page'));
      await tester.pumpAndSettle();
      expect(find.text('second page'), findsOneWidget);
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
    }

    expect(results, ['result', 'result']);
  });

  testWidgets('the opened page opens pages of its own', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.text('open page'));
    await tester.pumpAndSettle();

    press(tester, 'open third');
    press(tester, 'open third');
    await tester.pumpAndSettle();

    expect(find.text('third page'), findsOneWidget);
    Navigator.of(tester.element(find.text('third page'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('second page'), findsOneWidget);
  });

  testWidgets('a screen that is covered opens nothing', (tester) async {
    await pumpHome(tester);
    final home = tester.element(find.text('open page'));
    await tester.tap(find.text('open page'));
    await tester.pumpAndSettle();

    var opened = false;
    final result = openOnce(home, () => opened = true);

    expect(result, isNull);
    expect(opened, isFalse);
  });

  testWidgets('what opens a frame late, like a router page, is still '
      'opened once', (tester) async {
    var asked = 0;
    await tester.pumpWidget(
      sunbulaTestApp(
        Builder(
          builder: (context) => TextButton(
            // Asks, and lands nowhere yet: the route stays current.
            onPressed: () => openOnce(context, () => asked++),
            child: const Text('ask'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('ask'));
    await tester.tap(find.text('ask'));
    expect(asked, 1);

    // After a frame the screen may ask again.
    await tester.pump();
    await tester.tap(find.text('ask'));
    expect(asked, 2);
    await tester.pumpAndSettle();
  });

  group('a guard inside a guard', () {
    Future<BuildContext> pumpAsker(WidgetTester tester) async {
      await tester.pumpWidget(
        sunbulaTestApp(const Scaffold(body: Text('home'))),
      );
      return tester.element(find.text('home'));
    }

    testWidgets('lets the same tap through, and still drops a second tap', (
      tester,
    ) async {
      final home = await pumpAsker(tester);
      var opened = 0;
      // The row guards its tap and hands it to a callback that guards it
      // again, as the students tab and the router do.
      void tap() => openOnce(home, () => openOnce(home, () => opened++));

      tap();
      expect(opened, 1);
      tap();
      expect(opened, 1);

      await tester.pump();
      tap();
      expect(opened, 2);
    });

    testWidgets('opens the real page through both guards', (tester) async {
      await pumpHome(tester);
      final home = tester.element(find.text('open page'));
      void tap() =>
          openOnce(home, () => pushPage<void>(home, (_) => const _Second()));

      tap();
      tap();
      await tester.pumpAndSettle();

      expect(find.text('second page'), findsOneWidget);
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      expect(find.text('second page'), findsNothing);
    });

    testWidgets('lets through what a covered screen opens for the page above '
        'it', (tester) async {
      // A pushed page hands its tap to a callback of the screen under it,
      // which is covered by that page: the router's home under a circle's
      // page.
      await pumpHome(tester);
      final home = tester.element(find.text('open page'));
      await tester.tap(find.text('open page'));
      await tester.pumpAndSettle();
      final second = tester.element(find.text('second page'));

      var opened = 0;
      openOnce(second, () => openOnce(home, () => opened++));
      expect(opened, 1);

      // Alone, the covered screen still opens nothing.
      await tester.pump();
      openOnce(home, () => opened++);
      expect(opened, 1);
    });

    testWidgets('is a plain guard again once the outer one has thrown', (
      tester,
    ) async {
      final home = await pumpAsker(tester);
      expect(
        () => openOnce<void>(home, () => throw StateError('no page')),
        throwsStateError,
      );

      var opened = 0;
      // Still the frame of the throwing tap: dropped, not let through as if
      // nested in it.
      openOnce(home, () => opened++);
      expect(opened, 0);
      await tester.pump();
      openOnce(home, () => opened++);
      openOnce(home, () => opened++);
      expect(opened, 1);
    });

    testWidgets('a later tap is not nested in an open that awaits', (
      tester,
    ) async {
      final home = await pumpAsker(tester);
      final waiting = Completer<void>();
      var opened = 0;
      openOnce(home, () async {
        await waiting.future;
        opened++;
      });
      // The first open is waiting, not running: the second tap is dropped.
      openOnce(home, () => opened += 10);
      waiting.complete();
      await tester.pump();
      expect(opened, 1);
    });
  });
}
