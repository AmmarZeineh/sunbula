import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/feedback/arch_veil.dart';
import 'package:sunbula/core/design/feedback/arch_veil_view.dart';
import 'package:sunbula/core/design/feedback/failure_view.dart';
import 'package:sunbula/core/design/feedback/shimmer.dart';
import 'package:sunbula/core/design/feedback/shimmer_layouts.dart';
import 'package:sunbula/core/design/feedback/stale_data_banner.dart';
import 'package:sunbula/core/design/feedback/sunbula_snackbar.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/errors/failure_kind.dart';

import '../../../features/auth/auth_harness.dart';
import '../../../helpers/golden_harness.dart';

/// A page with a button that runs [onTap] with its context.
Future<void> pumpPage(
  WidgetTester tester,
  void Function(BuildContext context) onTap, {
  Widget? body,
}) {
  return pumpPhone(
    tester,
    Scaffold(
      body: Builder(
        builder: (context) => Column(
          children: [
            const SizedBox(height: 300),
            TextButton(
              onPressed: () => onTap(context),
              child: const Text('go'),
            ),
            ?body,
          ],
        ),
      ),
    ),
    textScale: 1,
    height: 690,
    topInset: 24,
  );
}

Color edgeColor(WidgetTester tester) =>
    tester.widget<ColoredBox>(find.byKey(SunbulaSnackbar.edgeKey)).color;

void reduceMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
}

int get runningTickers => SchedulerBinding.instance.transientCallbackCount;

void main() {
  group('snackbar', () {
    testWidgets('snackbar auto-dismisses after 4 s and closes with ✕', (
      tester,
    ) async {
      await pumpPage(
        tester,
        (context) => SunbulaSnackbar.show(
          context,
          title: 'لا يوجد اتصال بالإنترنت',
          detail: 'تحقق من الاتصال ثم حاول مجددًا',
        ),
      );

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
      expect(find.text('تحقق من الاتصال ثم حاول مجددًا'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 3900));
      expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.text('لا يوجد اتصال بالإنترنت'), findsNothing);

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(arabic.feedbackClose));
      await tester.pumpAndSettle();
      expect(find.text('لا يوجد اتصال بالإنترنت'), findsNothing);
    });

    testWidgets('only one snackbar at a time', (tester) async {
      var count = 0;
      await pumpPage(tester, (context) {
        count++;
        SunbulaSnackbar.show(context, title: 'رسالة $count');
      });

      await tester.tap(find.text('go'));
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(find.byType(SunbulaSnackbar), findsOneWidget);
      expect(find.text('رسالة 1'), findsNothing);
      expect(find.text('رسالة 2'), findsOneWidget);

      // The replacement gets its own four seconds.
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('رسالة 2'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.byType(SunbulaSnackbar), findsNothing);
    });

    testWidgets('success snackbar uses the emerald edge', (tester) async {
      var tone = SnackbarTone.success;
      await pumpPage(
        tester,
        (context) => SunbulaSnackbar.show(context, title: 'حُفظ', tone: tone),
      );

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(edgeColor(tester), SunbulaColors.emerald);

      tone = SnackbarTone.failure;
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(edgeColor(tester), SunbulaColors.rose);
    });

    testWidgets('a snackbar with an action stays until it is closed', (
      tester,
    ) async {
      var acted = 0;
      await pumpPage(
        tester,
        (context) => SunbulaSnackbar.show(
          context,
          title: 'لم يُرسل',
          actionLabel: 'إرسال الآن',
          onAction: () => acted++,
        ),
      );

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 10));
      expect(find.text('لم يُرسل'), findsOneWidget);
      await tester.tap(find.text('إرسال الآن'));
      expect(acted, 1);
    });

    testWidgets('a connection failure uses the approved no-connection copy', (
      tester,
    ) async {
      await pumpPage(
        tester,
        (context) => SunbulaSnackbar.showFailure(
          context,
          kind: FailureKind.connection,
          message: arabic.error_NETWORK,
        ),
      );

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
      expect(find.text('تحقق من الاتصال ثم حاول مجددًا'), findsOneWidget);
    });

    testWidgets('drops below the status bar', (tester) async {
      await pumpPage(
        tester,
        (context) => SunbulaSnackbar.show(context, title: 'حُفظ'),
      );

      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(
        tester.getTopLeft(find.byType(SunbulaSnackbar)).dy,
        greaterThanOrEqualTo(24),
      );
    });
  });

  group('arch veil', () {
    testWidgets('run shows one veil, blocks taps and back, then leaves', (
      tester,
    ) async {
      final first = Completer<void>();
      final second = Completer<void>();
      var taps = 0;
      late BuildContext page;
      await pumpPage(tester, (context) {
        taps++;
        page = context;
      });
      await tester.tap(find.text('go'));
      expect(taps, 1);

      ArchVeil.run(page, first.future, 'جارٍ الحفظ');
      ArchVeil.run(page, second.future, 'جارٍ الدخول');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(ArchVeilView), findsOneWidget);
      expect(find.text('جارٍ الدخول'), findsOneWidget);
      await tester.tap(find.text('go'), warnIfMissed: false);
      expect(taps, 1);
      expect(ModalRoute.of(page)!.popDisposition, RoutePopDisposition.doNotPop);

      first.complete();
      await tester.pump();
      expect(find.byType(ArchVeilView), findsOneWidget);
      second.complete();
      await tester.pump();
      await tester.pumpAndSettle();

      expect(find.byType(ArchVeilView), findsNothing);
      await tester.tap(find.text('go'));
      expect(taps, 2);
    });

    testWidgets('the snackbar shows above the veil', (tester) async {
      final wait = Completer<void>();
      late BuildContext page;
      await pumpPage(tester, (context) => page = context);
      await tester.tap(find.text('go'));

      ArchVeil.run(page, wait.future, 'جارٍ الدخول');
      SunbulaSnackbar.show(page, title: 'حُفظ', tone: SnackbarTone.success);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      final hit = tester.hitTestOnBinding(
        tester.getCenter(find.byType(SunbulaSnackbar)),
      );
      final snackbarBox = tester.renderObject(find.byType(SunbulaSnackbar));
      expect(hit.path.any((entry) => entry.target == snackbarBox), isTrue);
      wait.complete();
      await tester.pumpAndSettle();
    });
  });

  group('failure view', () {
    testWidgets('FailureView retry calls back', (tester) async {
      final retry = Completer<void>();
      var retries = 0;
      await pumpPhone(
        tester,
        Scaffold(
          body: FailureView(
            kind: FailureKind.connection,
            message:
                'لم نتمكن من تحميل الحلقات. تحقق من الاتصال ثم حاول مجددًا',
            onRetry: () {
              retries++;
              return retry.future;
            },
          ),
        ),
        textScale: 1,
      );

      expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(retries, 1);
      expect(find.byType(ArchVeilView), findsOneWidget);
      expect(find.text('جارٍ التحميل'), findsOneWidget);

      retry.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ArchVeilView), findsNothing);
    });

    testWidgets('stale data refreshes under the veil', (tester) async {
      var refreshes = 0;
      await pumpPhone(
        tester,
        Scaffold(
          body: Column(
            children: [
              StaleDataBanner(onRefresh: () async => refreshes++),
              const LastUpdatedLine('اليوم ٨:١٥ صباحًا'),
            ],
          ),
        ),
        textScale: 1,
      );

      expect(find.text('تعرض آخر بيانات محفوظة'), findsOneWidget);
      expect(find.text('آخر تحديث: اليوم ٨:١٥ صباحًا'), findsOneWidget);
      await tester.tap(find.text('تحديث'));
      await tester.pumpAndSettle();
      expect(refreshes, 1);
    });
  });

  group('reduced motion', () {
    testWidgets('reduced motion stops animations', (tester) async {
      reduceMotion(tester);
      final wait = Completer<void>();
      late BuildContext page;
      await pumpPage(tester, (context) => page = context);
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      ArchVeil.run(page, wait.future, 'جارٍ الدخول');
      SunbulaSnackbar.show(page, title: 'حُفظ', tone: SnackbarTone.success);
      await tester.pump();

      // Drawn and still, and in place at once: nothing left to animate.
      expect(find.byType(ArchVeilView), findsOneWidget);
      expect(find.byType(SunbulaSnackbar), findsOneWidget);
      expect(runningTickers, 0);
      final card = tester.getTopLeft(find.byType(SunbulaSnackbar));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.getTopLeft(find.byType(SunbulaSnackbar)), card);

      // Gone without a fade: no time passes.
      wait.complete();
      await tester.pump();
      await tester.pump();
      expect(find.byType(ArchVeilView), findsNothing);
      SunbulaSnackbar.hide(page);
      await tester.pump();
      expect(find.byType(SunbulaSnackbar), findsNothing);
    });

    testWidgets('shimmer is static with reduced motion', (tester) async {
      reduceMotion(tester);
      await pumpPhone(
        tester,
        const Scaffold(
          body: Shimmer(
            child: Column(children: [ShimmerLiftedCard(), ShimmerRows()]),
          ),
        ),
        textScale: 1,
      );

      expect(find.byType(ShimmerBlock), findsWidgets);
      expect(runningTickers, 0);
    });

    testWidgets('shimmer sweeps otherwise', (tester) async {
      await tester.pumpWidget(
        sunbulaTestApp(
          const Scaffold(body: Shimmer(child: ShimmerRows(count: 2))),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));

      expect(runningTickers, greaterThan(0));
    });
  });
}
