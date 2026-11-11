import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import 'hatch.dart';

/// The bar of the progress card: the share memorized by reciting in the app
/// (emerald), then the share from the paper sheet (gold stripes), on the leaf
/// tint. Shares are of all the Quran's words and are clamped to the bar.
class SplitProgressBar extends StatelessWidget {
  const SplitProgressBar({
    super.key,
    required this.appShare,
    required this.paperShare,
    this.height = 8,
  });

  /// 0 to 1.
  final double appShare;

  /// 0 to 1.
  final double paperShare;
  final double height;

  @override
  Widget build(BuildContext context) {
    final app = appShare.clamp(0.0, 1.0);
    final paper = paperShare.clamp(0.0, 1.0 - app);
    // Shares as whole parts of a thousand, so the row lays out by flex (and
    // can sit under an IntrinsicHeight).
    final appFlex = (app * 1000).round();
    final paperFlex = (paper * 1000).round();
    final restFlex = 1000 - appFlex - paperFlex;
    return ClipRRect(
      borderRadius: BorderRadius.circular(9),
      child: DecoratedBox(
        decoration: const BoxDecoration(color: SunbulaColors.leaf),
        child: SizedBox(
          height: height,
          child: Row(
            children: [
              if (appFlex > 0)
                Expanded(
                  flex: appFlex,
                  child: const ColoredBox(color: SunbulaColors.emerald),
                ),
              if (paperFlex > 0)
                Expanded(flex: paperFlex, child: const Hatch()),
              if (restFlex > 0) Spacer(flex: restFlex),
            ],
          ),
        ),
      ),
    );
  }
}

/// A key swatch beside a legend line: [color], or the hatch.
class LegendSwatch extends StatelessWidget {
  const LegendSwatch({super.key, this.color});

  /// Null for the paper hatch.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox.square(
        dimension: 9,
        child: color == null ? const Hatch() : ColoredBox(color: color),
      ),
    );
  }
}
