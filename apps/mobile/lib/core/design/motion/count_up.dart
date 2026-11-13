import 'package:flutter/widgets.dart';

import 'sunbula_motion.dart';

/// A number that counts up from zero to [value] when it first shows, and from
/// one value to the next when it changes: the tiles of a summary.
///
/// [format] writes each number on the way (the app's Eastern Arabic
/// numerals). Screen readers hear only the final value. With reduced motion
/// the value shows at once.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.format,
    this.style,
  });

  final int value;
  final String Function(int value) format;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: format(value),
      excludeSemantics: true,
      child: TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: value),
        duration: SunbulaMotion.of(context, SunbulaMotion.slow),
        curve: SunbulaMotion.enter,
        builder: (context, shown, _) =>
            Text(format(shown), style: style, maxLines: 1),
      ),
    );
  }
}
