import 'package:flutter/widgets.dart';

import 'sunbula_motion.dart';

/// Lets the rows and cards under it arrive one after the other, once: the
/// first time the screen's data appears.
///
/// Wrap the part of a screen that shows the data, and each row in an
/// [EntranceItem] with its place in the list. The entrance plays when this
/// widget is first built and never again: a rebuild, a row added later or a
/// row scrolled into view shows in place at once. With reduced motion
/// nothing moves at all.
class EntranceScope extends StatefulWidget {
  const EntranceScope({super.key, required this.child});

  final Widget child;

  @override
  State<EntranceScope> createState() => _EntranceScopeState();
}

class _EntranceScopeState extends State<EntranceScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SunbulaMotion.staggerTotal,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) {
      return;
    }
    _started = true;
    if (SunbulaMotion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _EntranceTimeline(animation: _controller, child: widget.child);
}

class _EntranceTimeline extends InheritedWidget {
  const _EntranceTimeline({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_EntranceTimeline oldWidget) =>
      animation != oldWidget.animation;
}

/// One row or card of an [EntranceScope]: fades in while rising a little, at
/// its turn. [index] is its place in the list; the rows after the first
/// [SunbulaMotion.staggerCount] arrive together with the last of them.
///
/// A row built after the entrance has played shows at once, or, with
/// [fadeWhenLate], with a short fade of its own: for a row that moves from
/// one list to another while the screen is open. Without a scope above it,
/// it is just its [child].
class EntranceItem extends StatefulWidget {
  const EntranceItem({
    super.key,
    required this.index,
    required this.child,
    this.fadeWhenLate = false,
  });

  final int index;
  final Widget child;
  final bool fadeWhenLate;

  @override
  State<EntranceItem> createState() => _EntranceItemState();
}

class _EntranceItemState extends State<EntranceItem>
    with SingleTickerProviderStateMixin {
  /// Null until first needed, and for good when the row arrives with the
  /// scope's timeline or in place.
  AnimationController? _late;
  Animation<double>? _progress;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_progress != null) {
      return;
    }
    final timeline = context
        .dependOnInheritedWidgetOfExactType<_EntranceTimeline>()
        ?.animation;
    if (timeline == null || SunbulaMotion.reduced(context)) {
      _progress = kAlwaysCompleteAnimation;
    } else if (!timeline.isCompleted) {
      _progress = CurvedAnimation(parent: timeline, curve: _turn(widget.index));
    } else if (widget.fadeWhenLate) {
      final controller = _late = AnimationController(
        vsync: this,
        duration: SunbulaMotion.base,
      )..forward();
      _progress = CurvedAnimation(
        parent: controller,
        curve: SunbulaMotion.enter,
      );
    } else {
      _progress = kAlwaysCompleteAnimation;
    }
  }

  /// The part of the scope's timeline in which the row at [index] arrives.
  static Curve _turn(int index) {
    final total = SunbulaMotion.staggerTotal.inMicroseconds;
    final step = SunbulaMotion.staggerStep.inMicroseconds;
    final place = index.clamp(0, SunbulaMotion.staggerCount - 1);
    final last = SunbulaMotion.staggerCount - 1;
    final begin = place * step / total;
    final length = (total - last * step) / total;
    return Interval(begin, begin + length, curve: SunbulaMotion.enter);
  }

  @override
  void dispose() {
    _late?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress!;
    if (progress == kAlwaysCompleteAnimation) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: progress,
      builder: (context, child) => Opacity(
        opacity: progress.value,
        child: Transform.translate(
          // A late row only fades: it is joining a list that stands still.
          offset: _late == null
              ? Offset(0, SunbulaMotion.rise * (1 - progress.value))
              : Offset.zero,
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}
