import 'package:flutter/widgets.dart';

import 'entrance.dart';
import 'sunbula_motion.dart';

/// How a [SunbulaSwitcher]'s new child arrives.
enum SwitchMotion {
  /// A cross-fade in place: loading to content, one card's text to another.
  fade,

  /// Fades in while rising from below: a card over the tab bar.
  rise,

  /// Fades in while moving a little in the reading direction: a step.
  shift,
}

/// Replaces [child] with a short cross-fade whenever its type or key
/// changes, and only then: a rebuild of the same child moves nothing.
///
/// Both children are laid out with the constraints of this widget, the old
/// one under the new one and anchored at [alignment], so nothing jumps while
/// they overlap. With reduced motion the new child simply replaces the old.
class SunbulaSwitcher extends StatelessWidget {
  const SunbulaSwitcher({
    super.key,
    required this.child,
    this.motion = SwitchMotion.fade,
    this.alignment = AlignmentDirectional.topStart,
    this.duration = SunbulaMotion.base,
  });

  final Widget child;
  final SwitchMotion motion;
  final AlignmentGeometry alignment;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: SunbulaMotion.of(context, duration),
      switchInCurve: SunbulaMotion.enter,
      switchOutCurve: SunbulaMotion.exit,
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        fit: StackFit.passthrough,
        children: [
          // What leaves no longer takes taps. Each child sits under the same
          // keyed wrapper before and after, so it keeps its state while it
          // leaves.
          for (final old in previous) IgnorePointer(key: old.key, child: old),
          if (current != null)
            IgnorePointer(key: current.key, ignoring: false, child: current),
        ],
      ),
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        return switch (motion) {
          SwitchMotion.fade => fade,
          SwitchMotion.rise => _Moved(
            animation: animation,
            from: const Offset(0, SunbulaMotion.rise),
            child: fade,
          ),
          SwitchMotion.shift => SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(SunbulaMotion.shift, 0),
              end: Offset.zero,
            ).animate(animation),
            textDirection: Directionality.of(context),
            child: fade,
          ),
        };
      },
      child: child,
    );
  }
}

/// Moves [child] from [from] (logical points) to its place as [animation]
/// runs. At rest it paints the child untouched.
class _Moved extends AnimatedWidget {
  const _Moved({
    required Animation<double> animation,
    required this.from,
    required this.child,
  }) : super(listenable: animation);

  final Offset from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    return Transform.translate(offset: from * (1 - t), child: child);
  }
}

/// A screen changing from one kind of state to another: the placeholder
/// gives way to the content with a short cross-fade, and with [entrance] the
/// content's rows (its `EntranceItem`s) arrive one after the other.
///
/// [kind] names the kind of state shown, usually the state's type. The fade
/// and the entrance play only when it changes: new data of the same kind is
/// simply shown.
class StateSwitcher extends StatelessWidget {
  const StateSwitcher({
    super.key,
    required this.kind,
    required this.child,
    this.entrance = false,
  });

  final Object kind;
  final bool entrance;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SunbulaSwitcher(
      child: KeyedSubtree(
        key: ValueKey(kind),
        child: entrance ? EntranceScope(child: child) : child,
      ),
    );
  }
}
