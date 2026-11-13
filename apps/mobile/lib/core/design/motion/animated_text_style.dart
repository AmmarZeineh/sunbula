import 'package:flutter/widgets.dart';

import 'sunbula_motion.dart';

/// Gives the text under it [style], and animates to a new one when it
/// changes: a label that takes its selected color and weight.
///
/// [style] is laid over the style around it, exactly as a `Text` with that
/// style would do, so at rest the text is drawn the same as without this
/// widget. With reduced motion the style simply changes.
class AnimatedTextStyle extends StatelessWidget {
  const AnimatedTextStyle({
    super.key,
    required this.style,
    required this.child,
    this.maxLines,
    this.overflow = TextOverflow.clip,
    this.textAlign,
  });

  final TextStyle style;
  final int? maxLines;
  final TextOverflow overflow;
  final TextAlign? textAlign;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedDefaultTextStyle(
      style: DefaultTextStyle.of(context).style.merge(style),
      duration: SunbulaMotion.of(context, SunbulaMotion.fast),
      curve: SunbulaMotion.enter,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
      child: child,
    );
  }
}
