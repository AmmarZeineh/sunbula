import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/feedback/feedback_host.dart';
import 'package:sunbula/core/design/theme.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/l10n/app_localizations.dart';

/// The narrowest phone the app supports, in logical points.
const double kNarrowWidth = 320;

/// Every golden is recorded at the default text scale and at 1.3.
const List<double> kTextScales = [1.0, 1.3];

const Key _subjectKey = ValueKey<String>('golden-subject');
const Key _appKey = ValueKey<String>('golden-app');

/// The file name suffix for a text scale, for example `1.3`.
String scaleTag(double textScale) => textScale.toStringAsFixed(1);

/// Wraps [child] in the app's theme, the Arabic locale and right-to-left,
/// under the app's feedback host (the veil and snackbar layers), as the app
/// does.
Widget sunbulaTestApp(Widget child) {
  return MaterialApp(
    builder: (context, navigator) => RepaintBoundary(
      key: _appKey,
      child: SunbulaFeedbackHost(child: navigator!),
    ),
    theme: sunbulaTheme(),
    locale: const Locale('ar'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    debugShowCheckedModeBanner: false,
    home: child,
  );
}

/// Sets up a phone-sized view at [textScale] and pumps [child].
///
/// [topInset] and [bottomInset] simulate the system status and home bars.
/// With [settleFor], time runs that long instead of until every animation
/// ends (for a subject that animates without end, such as a shimmer).
Future<void> pumpPhone(
  WidgetTester tester,
  Widget child, {
  required double textScale,
  double width = kNarrowWidth,
  double height = 900,
  double topInset = 0,
  double bottomInset = 0,
  Duration? settleFor,
}) async {
  const pixelRatio = 2.0;
  tester.view
    ..devicePixelRatio = pixelRatio
    ..physicalSize = Size(width * pixelRatio, height * pixelRatio)
    ..padding = FakeViewPadding(
      top: topInset * pixelRatio,
      bottom: bottomInset * pixelRatio,
    )
    ..viewPadding = FakeViewPadding(
      top: topInset * pixelRatio,
      bottom: bottomInset * pixelRatio,
    );
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(sunbulaTestApp(child));
  if (settleFor == null) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(settleFor);
  }
}

/// Pumps [subject] at the top of a [width]-wide phone, on [background], sized
/// to its content so the golden captures only the component.
Future<void> pumpGoldenSubject(
  WidgetTester tester,
  Widget subject, {
  required double textScale,
  double width = kNarrowWidth,
  Color background = SunbulaColors.ivory,
  Duration? settleFor,
}) {
  return pumpPhone(
    tester,
    Align(
      alignment: Alignment.topCenter,
      child: RepaintBoundary(
        key: _subjectKey,
        child: Material(
          color: background,
          // Unbounded height, so a subject that is a column hugs its content.
          child: SizedBox(
            width: width,
            child: Column(mainAxisSize: MainAxisSize.min, children: [subject]),
          ),
        ),
      ),
    ),
    textScale: textScale,
    width: width,
    settleFor: settleFor,
  );
}

/// Finds the subject pumped by [pumpGoldenSubject].
Finder get goldenSubject => find.byKey(_subjectKey);

/// The whole app pumped by [pumpPhone], with the veil and the snackbar.
Finder get goldenApp => find.byKey(_appKey);
