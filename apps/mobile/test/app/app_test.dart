import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/app.dart';
import 'package:sunbula/core/design/widgets/arched_header.dart';
import 'package:sunbula/core/design/widgets/mihrab_tab_bar.dart';

void main() {
  testWidgets('opens right-to-left in Arabic on the placeholder home', (
    tester,
  ) async {
    await tester.pumpWidget(const SunbulaApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(ArchedHeader));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Localizations.localeOf(context), const Locale('ar'));
    expect(find.text('سنبلة'), findsWidgets);
    expect(find.byType(MihrabTabBar), findsOneWidget);
  });

  testWidgets('the tab bar switches the current tab', (tester) async {
    await tester.pumpWidget(const SunbulaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('حسابي'));
    await tester.pump();

    final bar = tester.widget<MihrabTabBar>(find.byType(MihrabTabBar));
    expect(bar.currentIndex, 2);
  });
}
