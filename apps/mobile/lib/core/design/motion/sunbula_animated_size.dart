import 'package:flutter/widgets.dart';

import 'sunbula_motion.dart';

/// Gives [child] room smoothly as its size changes, anchored at
/// [alignment], over [SunbulaMotion.base].
///
/// With reduced motion the room simply changes: an `AnimatedSize` given no
/// time asserts when its child's size changes, so none is built then.
class SunbulaAnimatedSize extends StatelessWidget {
  const SunbulaAnimatedSize({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    if (SunbulaMotion.reduced(context)) {
      return child;
    }
    return AnimatedSize(
      duration: SunbulaMotion.base,
      curve: SunbulaMotion.standard,
      alignment: alignment,
      child: child,
    );
  }
}
