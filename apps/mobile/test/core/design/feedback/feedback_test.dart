import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
import 'package:sunbula/core/network/api_failure.dart';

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

    testWidgets('the longest auth message shows in full at 320 pt and text '
        'scale 1.3', (tester) async {
      await pumpPhone(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => SunbulaSnackbar.show(
                context,
                title: arabic.error_ACCOUNT_ALREADY_ACTIVE,
                detail: arabic.feedbackNoConnectionDetail,
              ),
              child: const Text('go'),
            ),
          ),
        ),
        textScale: 1.3,
        height: 690,
        topInset: 24,
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      for (final text in [
        arabic.error_ACCOUNT_ALREADY_ACTIVE,
        arabic.feedbackNoConnectionDetail,
      ]) {
        final finder = find.text(text);
        final widget = tester.widget<Text>(finder);
        expect(widget.maxLines, isNull, reason: text);
        expect(widget.overflow, isNot(TextOverflow.ellipsis), reason: text);
        final paragraph = tester.renderObject<RenderParagraph>(finder);
        expect(paragraph.didExceedMaxLines, isFalse, reason: text);
        // Wholly inside the card, not scrolled away.
        final card = tester.getRect(find.byType(SunbulaSnackbar));
        final lines = tester.getRect(finder);
        expect(card.top <= lines.top && lines.bottom <= card.bottom, isTrue);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a very long message scrolls inside a card of at most 40% of '
        'the screen', (tester) async {
      await pumpPage(
        tester,
        (context) => SunbulaSnackbar.show(
          context,
          title: List.filled(40, arabic.error_ACCOUNT_ALREADY_ACTIVE).join(' '),
        ),
      );
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byType(SunbulaSnackbar)).height,
        lessThanOrEqualTo(690 * SunbulaSnackbar.maxHeightShare),
      );
      expect(
        find.descendant(
          of: find.byType(SunbulaSnackbar),
          matching: find.byType(Scrollable),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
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

    for (final (thrown, title) in [
      (const NetworkFailure(), 'لا يوجد اتصال بالإنترنت'),
      (StateError('bug'), arabic.error_UNKNOWN),
    ]) {
      testWidgets('a retry that throws ${thrown.runtimeType} drops the '
          'snackbar', (tester) async {
        await pumpPhone(
          tester,
          Scaffold(
            body: FailureView(
              kind: FailureKind.connection,
              onRetry: () async => throw thrown,
            ),
          ),
          textScale: 1,
        );

        await tester.tap(find.text('إعادة المحاولة'));
        await tester.pumpAndSettle();

        expect(find.byType(ArchVeilView), findsNothing);
        expect(
          find.descendant(
            of: find.byType(SunbulaSnackbar),
            matching: find.text(title),
          ),
          findsOneWidget,
        );
        // Anything but an API failure is a bug, and is reported as one.
        expect(
          tester.takeException(),
          thrown is ApiFailure ? isNull : same(thrown),
        );
        await tester.pump(SunbulaSnackbar.duration);
        await tester.pumpAndSettle();
      });
    }

    testWidgets('a retry that fails with a bug reports it with its stack '
        'before the snackbar', (tester) async {
      final reports = <FlutterErrorDetails>[];
      var snackbarAtReport = true;
      final previous = FlutterError.onError;
      FlutterError.onError = (details) {
        reports.add(details);
        snackbarAtReport = find.byType(SunbulaSnackbar).evaluate().isNotEmpty;
      };
      try {
        await pumpPhone(
          tester,
          Scaffold(
            body: FailureView(
              kind: FailureKind.connection,
              onRetry: () async => throw StateError('bug'),
            ),
          ),
          textScale: 1,
        );

        await tester.tap(find.text('إعادة المحاولة'));
        await tester.pumpAndSettle();
      } finally {
        FlutterError.onError = previous;
      }

      expect(reports, hasLength(1));
      expect(reports.single.exception, isA<StateError>());
      expect(reports.single.stack, isNotNull);
      expect(snackbarAtReport, isFalse);
      expect(find.byType(SunbulaSnackbar), findsOneWidget);
      await tester.pump(SunbulaSnackbar.duration);
      await tester.pumpAndSettle();
    });

    testWidgets('a retry that fails with a raw DioException shows the API '
        'failure it stands for', (tester) async {
      await pumpPhone(
        tester,
        Scaffold(
          body: FailureView(
            kind: FailureKind.server,
            onRetry: () async => throw DioException.connectionError(
              requestOptions: RequestOptions(path: '/api/v1/me'),
              reason: 'offline',
            ),
          ),
        ),
        textScale: 1,
      );

      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.byType(SunbulaSnackbar),
          matching: find.text('لا يوجد اتصال بالإنترنت'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pump(SunbulaSnackbar.duration);
      await tester.pumpAndSettle();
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

    testWidgets('screen readers hear one "جارٍ التحميل" for a shimmer', (
      tester,
    ) async {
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

      expect(find.bySemanticsLabel('جارٍ التحميل'), findsOneWidget);
    });

    testWidgets('shimmer blocks have intrinsic sizes', (tester) async {
      reduceMotion(tester);
      await pumpPhone(
        tester,
        const Scaffold(
          body: Shimmer(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ShimmerBlock(width: 40, height: 40),
                  Expanded(child: ShimmerBlock(height: 12)),
                ],
              ),
            ),
          ),
        ),
        textScale: 1,
      );

      expect(tester.getSize(find.byType(IntrinsicHeight)).height, 40);
      expect(tester.takeException(), isNull);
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
