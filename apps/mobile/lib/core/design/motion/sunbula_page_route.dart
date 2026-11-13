import 'package:flutter/cupertino.dart' show CupertinoRouteTransitionMixin;
import 'package:flutter/material.dart';

import 'sunbula_motion.dart';

/// The app's one page transition: the new page fades in while moving a
/// little in the reading direction (from the left in right-to-left), and
/// leaves the same way.
///
/// The theme uses it for every page the router builds, and
/// [SunbulaPageRoute] for every page pushed by hand, so the two cannot
/// differ. On iOS the pages keep the system's slide instead: the back swipe
/// from the screen's edge belongs to that transition, and a page that fades
/// cannot be dragged. With reduced motion the page simply appears.
class SunbulaPageTransitionsBuilder extends PageTransitionsBuilder {
  const SunbulaPageTransitionsBuilder();

  @override
  Duration get transitionDuration => SunbulaMotion.slow;

  @override
  Duration get reverseTransitionDuration => SunbulaMotion.base;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (SunbulaMotion.reduced(context)) {
      return child;
    }
    if (Theme.of(context).platform == TargetPlatform.iOS) {
      return CupertinoRouteTransitionMixin.buildPageTransitions<T>(
        route,
        context,
        animation,
        secondaryAnimation,
        child,
      );
    }
    final arriving = CurvedAnimation(
      parent: animation,
      curve: SunbulaMotion.enter,
      reverseCurve: SunbulaMotion.exit,
    );
    return FadeTransition(
      opacity: arriving,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(SunbulaMotion.shift, 0),
          end: Offset.zero,
        ).animate(arriving),
        textDirection: Directionality.of(context),
        child: child,
      ),
    );
  }
}

/// [SunbulaPageTransitionsBuilder] on every platform, for the app's theme.
final PageTransitionsTheme sunbulaPageTransitions = PageTransitionsTheme(
  builders: {
    for (final platform in TargetPlatform.values)
      platform: const SunbulaPageTransitionsBuilder(),
  },
);

/// A page pushed over the current one with the app's transition, whatever
/// the theme around it: use it for every `Navigator.push`.
class SunbulaPageRoute<T> extends MaterialPageRoute<T> {
  SunbulaPageRoute({required super.builder, super.settings});

  static const SunbulaPageTransitionsBuilder _transitions =
      SunbulaPageTransitionsBuilder();

  @override
  Duration get transitionDuration => _transitions.transitionDuration;

  @override
  Duration get reverseTransitionDuration =>
      _transitions.reverseTransitionDuration;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _transitions.buildTransitions<T>(
    this,
    context,
    animation,
    secondaryAnimation,
    child,
  );
}
