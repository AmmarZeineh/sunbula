import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/feedback/arch_veil.dart';
import 'package:sunbula/core/design/feedback/failure_view.dart';
import 'package:sunbula/core/design/feedback/field_error.dart';
import 'package:sunbula/core/design/feedback/shimmer.dart';
import 'package:sunbula/core/design/feedback/shimmer_layouts.dart';
import 'package:sunbula/core/design/feedback/stale_data_banner.dart';
import 'package:sunbula/core/design/feedback/sunbula_snackbar.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/arched_header.dart';
import 'package:sunbula/core/design/widgets/raised_by.dart';
import 'package:sunbula/core/design/widgets/sunbula_text_field.dart';
import 'package:sunbula/core/errors/failure_kind.dart';

import '../../../features/auth/auth_harness.dart';
import '../../../helpers/golden_harness.dart';
import '../../../helpers/tolerant_goldens.dart';

const _goldens = '../../../goldens';

/// A screen under the arched header, to see each widget over a real page.
Widget _page({required Widget body}) => Scaffold(
  body: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const ArchedHeader(title: 'مسجد الإيمان', subtitle: 'الحلقات'),
      Expanded(child: body),
    ],
  ),
);

void main() {
  // The veil's blur and the failure view's shadow rasterize a few pixels
  // differently on CI's x86_64 than on arm64.
  useTolerantGoldens('test/core/design/feedback/feedback_golden_test.dart');

  for (final scale in kTextScales) {
    final tag = scaleTag(scale);

    testWidgets('arch veil at text scale $scale', (tester) async {
      await pumpPhone(
        tester,
        _page(body: const SizedBox()),
        textScale: scale,
        height: 690,
        topInset: 28,
      );
      final page = tester.element(find.byType(Scaffold));
      unawaited(ArchVeil.run(page, Completer<void>().future, 'جارٍ الدخول'));
      await tester.pump();
      // Into the cycle: the outer arch most of the way drawn.
      await tester.pump(const Duration(milliseconds: 700));

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/arch_veil_$tag.png'),
      );
    }, tags: 'golden');

    for (final success in [false, true]) {
      final name = success ? 'snackbar_success' : 'snackbar_failure';
      testWidgets('$name at text scale $scale', (tester) async {
        await pumpPhone(
          tester,
          _page(body: const SizedBox()),
          textScale: scale,
          height: 300,
          topInset: 28,
        );
        final page = tester.element(find.byType(Scaffold));
        if (success) {
          SunbulaSnackbar.show(page, title: 'حُفظ', tone: SnackbarTone.success);
        } else {
          SunbulaSnackbar.showFailure(
            page,
            kind: FailureKind.connection,
            message: arabic.error_NETWORK,
          );
        }
        await tester.pumpAndSettle();

        await expectLater(
          goldenApp,
          matchesGoldenFile('$_goldens/${name}_$tag.png'),
        );
        await tester.pump(SunbulaSnackbar.duration);
        await tester.pumpAndSettle();
      }, tags: 'golden');
    }

    testWidgets('a long snackbar at text scale $scale', (tester) async {
      await pumpPhone(
        tester,
        _page(body: const SizedBox()),
        textScale: scale,
        height: 360,
        topInset: 28,
      );
      SunbulaSnackbar.show(
        tester.element(find.byType(Scaffold)),
        title: arabic.error_ACCOUNT_ALREADY_ACTIVE,
      );
      await tester.pumpAndSettle();

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/snackbar_long_$tag.png'),
      );
      await tester.pump(SunbulaSnackbar.duration);
      await tester.pumpAndSettle();
    }, tags: 'golden');

    testWidgets('field errors at text scale $scale', (tester) async {
      final phone = TextEditingController(text: '0944');
      final password = TextEditingController(text: 'secret');
      addTearDown(phone.dispose);
      addTearDown(password.dispose);
      await pumpGoldenSubject(
        tester,
        Padding(
          padding: const EdgeInsets.all(SunbulaSpace.gutter),
          child: Column(
            children: [
              SunbulaTextField(
                label: 'رقم الهاتف',
                controller: phone,
                ltr: true,
                error: FieldError(arabic.error_INVALID_PHONE),
              ),
              const SizedBox(height: SunbulaSpace.md),
              SunbulaTextField(
                label: 'كلمة المرور',
                controller: password,
                obscure: true,
                error: const FieldError(),
              ),
            ],
          ),
        ),
        textScale: scale,
      );

      await expectLater(
        goldenSubject,
        matchesGoldenFile('$_goldens/field_error_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('failure view at text scale $scale', (tester) async {
      await pumpPhone(
        tester,
        _page(
          body: FailureView(
            kind: FailureKind.connection,
            message:
                'لم نتمكن من تحميل الحلقات. تحقق من الاتصال ثم حاول مجددًا',
            onRetry: () async {},
          ),
        ),
        textScale: scale,
        height: 690,
        topInset: 28,
      );

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/failure_view_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('stale data banner at text scale $scale', (tester) async {
      await pumpPhone(
        tester,
        Scaffold(
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ArchedHeader(title: 'مسجد الإيمان', subtitle: 'الحلقات'),
              RaisedBy(
                overlap: 18,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SunbulaSpace.gutter,
                  ),
                  child: StaleDataBanner(onRefresh: () async {}),
                ),
              ),
              const LastUpdatedLine('اليوم ٨:١٥ صباحًا'),
            ],
          ),
        ),
        textScale: scale,
        height: 420,
        topInset: 28,
      );

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/stale_data_banner_$tag.png'),
      );
    }, tags: 'golden');

    testWidgets('shimmer at text scale $scale', (tester) async {
      await pumpPhone(
        tester,
        const Scaffold(
          body: Shimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ArchedHeader(title: 'حلقة الفجر', subtitle: 'الثلاثاء'),
                ShimmerLiftedCard(),
                SizedBox(height: SunbulaSpace.lg),
                ShimmerRows(count: 4),
              ],
            ),
          ),
        ),
        textScale: scale,
        height: 520,
        topInset: 28,
        // Mid-sweep, so the light shows.
        settleFor: const Duration(milliseconds: 800),
      );

      await expectLater(
        goldenApp,
        matchesGoldenFile('$_goldens/shimmer_$tag.png'),
      );
    }, tags: 'golden');
  }
}
