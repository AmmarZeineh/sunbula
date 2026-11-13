import 'package:flutter/material.dart';

import '../navigation/open_once.dart';
import '../tokens.dart';

/// Shows [builder] in the app's bottom sheet: white, rounded at the top,
/// over the mockup's dimmed ground. The sheet grows with the keyboard.
///
/// It opens through [openOnce], so a double tap shows one sheet; a dropped
/// tap completes with null, like a dismissed sheet.
Future<T?> showSunbulaSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) async => openOnce<Future<T?>>(context, () => _show<T>(context, builder));

Future<T?> _show<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: SunbulaColors.surface,
      barrierColor: SunbulaColors.ink.withValues(alpha: 0.42),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(SunbulaRadius.sheet),
        ),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: builder(context),
      ),
    );

/// The small bar at the top of a sheet.
class SheetGrab extends StatelessWidget {
  const SheetGrab({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 40,
      height: 4,
      margin: const EdgeInsets.only(bottom: SunbulaSpace.md),
      decoration: BoxDecoration(
        color: SunbulaColors.rule,
        borderRadius: BorderRadius.circular(9),
      ),
    ),
  );
}
