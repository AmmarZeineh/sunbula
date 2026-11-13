import 'package:flutter/widgets.dart';

import 'sunbula_motion.dart';

/// A piece that comes and goes in place, such as the offline pill, the
/// stale-data card or the message under a field: [child] fades in while the
/// content below makes room for it, and once [child] is null it fades out
/// while the room closes, both together over [SunbulaMotion.base]. A new
/// [child] while it shows is simply shown.
///
/// What shows when the screen is first built is in place at once: only a
/// change moves. With reduced motion the piece simply appears and goes.
class SunbulaReveal extends StatefulWidget {
  const SunbulaReveal({super.key, required this.child});

  /// What shows; null for nothing.
  final Widget? child;

  @override
  State<SunbulaReveal> createState() => _SunbulaRevealState();
}

class _SunbulaRevealState extends State<SunbulaReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SunbulaMotion.base,
    value: widget.child == null ? 0 : 1,
  );

  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: SunbulaMotion.enter,
    reverseCurve: SunbulaMotion.exit,
  );

  /// The last child shown: still drawn while it goes.
  Widget? _shown;

  @override
  void initState() {
    super.initState();
    _shown = widget.child;
  }

  @override
  void didUpdateWidget(SunbulaReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    final child = widget.child;
    if (child != null) {
      _shown = child;
    }
    if (SunbulaMotion.reduced(context)) {
      _controller.value = child == null ? 0 : 1;
    } else if (child != null) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (SunbulaMotion.reduced(context)) {
      return widget.child ?? const SizedBox.shrink();
    }
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, _) {
        final shown = _shown;
        if (_controller.isDismissed || shown == null) {
          return const SizedBox.shrink();
        }
        final open = _curve.value;
        // Clipped only while the room changes: at rest a lifted card's
        // shadow, or a part raised over the header, shows in full.
        return ClipRect(
          clipBehavior: open < 1 ? Clip.hardEdge : Clip.none,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: open,
            child: FadeTransition(opacity: _curve, child: shown),
          ),
        );
      },
    );
  }
}
