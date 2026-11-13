import 'package:flutter/widgets.dart';

import 'sunbula_motion.dart';

/// Gentle press feedback: [child] shrinks a little while a finger is on it
/// and springs back when it lifts. It only watches the pointer, so the
/// button underneath takes the tap as before. Nothing moves while not
/// [enabled], or with reduced motion.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool pressed) {
    if (pressed != _pressed) {
      setState(() => _pressed = pressed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pressed =
        _pressed && widget.enabled && !SunbulaMotion.reduced(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: pressed ? SunbulaMotion.pressedScale : 1,
        duration: SunbulaMotion.fast,
        curve: SunbulaMotion.enter,
        child: widget.child,
      ),
    );
  }
}
