import 'package:flutter/widgets.dart';

/// How the app moves (owner: subtle and premium): short, eased out, never in
/// the way of a tap. Screens take their durations and curves from here, and
/// their animated widgets from this folder, never from numbers of their own.
///
/// Every animation respects reduced motion: where the system asks for none,
/// [of] gives no time at all, so the final state shows at once.
abstract final class SunbulaMotion {
  /// A press, a color or a weight changing in place.
  static const Duration fast = Duration(milliseconds: 150);

  /// One piece of a screen replacing another: a step, a card, a tab.
  static const Duration base = Duration(milliseconds: 220);

  /// A whole page arriving, and a number counting up.
  static const Duration slow = Duration(milliseconds: 320);

  /// What arrives slows into place.
  static const Curve enter = Curves.easeOutCubic;

  /// What leaves gets out of the way.
  static const Curve exit = Curves.easeInCubic;

  /// A change in place, such as a size.
  static const Curve standard = Curves.easeInOutCubic;

  /// How far a button shrinks while pressed.
  static const double pressedScale = 0.97;

  /// How far a page or a step travels as it fades in, as a share of its
  /// width, in the reading direction.
  static const double shift = 0.04;

  /// How far a row or a card rises as it fades in, in logical points.
  static const double rise = 10;

  /// The first rows of a list arrive one after the other, this far apart.
  /// Only [staggerCount] of them wait their turn, so the longest list is in
  /// place within [staggerTotal].
  static const Duration staggerStep = Duration(milliseconds: 25);
  static const int staggerCount = 8;
  static const Duration staggerTotal = Duration(milliseconds: 395);

  /// Whether the system asks for no motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// [duration], or no time at all with reduced motion.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;
}
