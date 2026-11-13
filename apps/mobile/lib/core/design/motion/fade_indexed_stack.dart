import 'package:flutter/widgets.dart';

import 'sunbula_motion.dart';

/// An `IndexedStack` that cross-fades from one child to the next: every
/// child stays built, with its state, and only the one at [index] shows.
///
/// While they overlap, the child that leaves no longer takes taps; a hidden
/// child is off stage with its animations paused, as in an `IndexedStack`.
/// With reduced motion the children simply swap.
class FadeIndexedStack extends StatefulWidget {
  const FadeIndexedStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<FadeIndexedStack> createState() => _FadeIndexedStackState();
}

class _FadeIndexedStackState extends State<FadeIndexedStack>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SunbulaMotion.base,
    value: 1,
  );
  late final Animation<double> _in = CurvedAnimation(
    parent: _controller,
    curve: SunbulaMotion.enter,
  );
  late final Animation<double> _out = ReverseAnimation(_in);

  /// The child fading out, while the fade runs.
  int? _leaving;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && _leaving != null) {
        setState(() => _leaving = null);
      }
    });
  }

  @override
  void didUpdateWidget(FadeIndexedStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index == oldWidget.index) {
      return;
    }
    if (SunbulaMotion.reduced(context)) {
      _leaving = null;
      _controller.value = 1;
    } else {
      _leaving = oldWidget.index;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          _Layer(
            // The same place in the tree whatever shows, so state is kept.
            key: ValueKey(i),
            shown: i == widget.index,
            leaving: i == _leaving,
            opacity: i == widget.index ? _in : _out,
            child: widget.children[i],
          ),
      ],
    );
  }
}

class _Layer extends StatelessWidget {
  const _Layer({
    super.key,
    required this.shown,
    required this.leaving,
    required this.opacity,
    required this.child,
  });

  final bool shown;
  final bool leaving;
  final Animation<double> opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final visible = shown || leaving;
    return Offstage(
      offstage: !visible,
      child: TickerMode(
        enabled: visible,
        child: IgnorePointer(
          ignoring: !shown,
          child: FadeTransition(
            opacity: visible ? opacity : kAlwaysCompleteAnimation,
            child: child,
          ),
        ),
      ),
    );
  }
}
