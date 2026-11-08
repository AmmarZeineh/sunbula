import 'package:flutter/material.dart';

import '../core/design/theme.dart';
import '../l10n/app_localizations.dart';
import 'placeholder_home.dart';

/// The root widget: Arabic, right-to-left, in the Sunbula theme.
class SunbulaApp extends StatelessWidget {
  const SunbulaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: sunbulaTheme(),
      locale: const Locale('ar'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      debugShowCheckedModeBanner: false,
      home: const PlaceholderHome(),
    );
  }
}
