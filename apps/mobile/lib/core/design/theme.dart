import 'package:flutter/material.dart';

import 'motion/sunbula_page_route.dart';
import 'tokens.dart';

/// The app's single light theme, built from the design tokens.
ThemeData sunbulaTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: SunbulaColors.emerald,
    onPrimary: SunbulaColors.surface,
    primaryContainer: SunbulaColors.leaf,
    onPrimaryContainer: SunbulaColors.night,
    secondary: SunbulaColors.gold,
    onSecondary: SunbulaColors.night,
    secondaryContainer: SunbulaColors.goldPale,
    onSecondaryContainer: SunbulaColors.night,
    tertiary: SunbulaColors.night,
    onTertiary: SunbulaColors.ivory,
    error: SunbulaColors.rose,
    onError: SunbulaColors.surface,
    surface: SunbulaColors.surface,
    onSurface: SunbulaColors.ink,
    onSurfaceVariant: SunbulaColors.mute,
    outline: SunbulaColors.rule,
    outlineVariant: SunbulaColors.rule,
  );

  TextStyle ink(TextStyle style) => style.copyWith(color: SunbulaColors.ink);
  TextStyle night(TextStyle style) =>
      style.copyWith(color: SunbulaColors.night);
  final textTheme = TextTheme(
    displaySmall: night(SunbulaType.number),
    headlineSmall: night(SunbulaType.headerTitle),
    titleLarge: night(SunbulaType.title),
    titleMedium: ink(SunbulaType.nameLarge),
    titleSmall: ink(SunbulaType.name),
    bodyLarge: ink(SunbulaType.body),
    bodyMedium: ink(SunbulaType.body),
    bodySmall: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
    labelLarge: ink(SunbulaType.button),
    labelMedium: ink(SunbulaType.label),
    labelSmall: SunbulaType.tab.copyWith(color: SunbulaColors.mute),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: SunbulaColors.ivory,
    canvasColor: SunbulaColors.ivory,
    fontFamily: SunbulaType.readex,
    textTheme: textTheme,
    pageTransitionsTheme: sunbulaPageTransitions,
    dividerTheme: const DividerThemeData(
      color: SunbulaColors.rule,
      thickness: 1,
      space: 1,
    ),
    iconTheme: const IconThemeData(color: SunbulaColors.night),
  );
}
