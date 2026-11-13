import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion/animated_text_style.dart';
import '../motion/sunbula_motion.dart';
import '../tokens.dart';

/// One destination in a [MihrabTabBar].
@immutable
class MihrabTab {
  const MihrabTab({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// The app's bottom bar: white, with the role's home raised in the middle as
/// a deep-green arch (a mihrab) ringed in white and pale gold.
///
/// [tabs] run from the right in right-to-left. The tab at [centerIndex] is
/// drawn as the raised bubble; [currentIndex] is the selected tab, its icon
/// and label taking their selected color and weight with a short fade.
///
/// The bubble rises [overhang] points above the bar, and the widget's height
/// includes that band. At a text scale above 1 the bar grows by the labels'
/// extra line height, so the center label, which sits under the bubble, keeps
/// the room below it that it has at 1. Use it as `Scaffold.bottomNavigationBar` with
/// `extendBody: true` so content shows through beside the bubble; taps there
/// pass through to the content.
class MihrabTabBar extends StatelessWidget {
  const MihrabTabBar({
    super.key,
    required this.tabs,
    required this.centerIndex,
    required this.currentIndex,
    required this.onTap,
  }) : assert(centerIndex >= 0 && centerIndex < tabs.length),
       assert(currentIndex >= 0 && currentIndex < tabs.length);

  final List<MihrabTab> tabs;
  final int centerIndex;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Height of the white bar at text scale 1, above the bottom safe area.
  static const double barHeight = 78;

  /// Labels scale up to this factor, and the bar with them.
  static const double maxTextScale = 1.3;

  /// How far the bubble and its rings reach above the bar.
  static const double overhang = _bubbleRise + _outerRing;

  static const double _tabWidth = 80;
  static const double _tabTop = 12;
  static const double _bubbleWidth = 64;
  static const double _bubbleHeight = 72;
  static const double _bubbleRise = 18;
  static const double _innerRing = 5;
  static const double _outerRing = 6;

  /// How much taller than [barHeight] the bar is at [textScaler].
  static double labelGrowth(TextScaler textScaler) {
    final fontSize = SunbulaType.tab.fontSize!;
    final scaled = textScaler
        .clamp(maxScaleFactor: maxTextScale)
        .scale(fontSize);
    return math.max(0, (scaled - fontSize) * SunbulaType.tab.height!);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final growth = labelGrowth(MediaQuery.textScalerOf(context));
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: maxTextScale,
      child: SizedBox(
        height: overhang + barHeight + growth + bottomInset,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Positioned.fill(
              top: overhang,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: SunbulaColors.surface,
                  border: Border(top: BorderSide(color: SunbulaColors.rule)),
                ),
              ),
            ),
            Positioned.fill(
              bottom: bottomInset,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    SizedBox(
                      width: _tabWidth,
                      child: i == centerIndex
                          ? _CenterTab(
                              tab: tabs[i],
                              selected: i == currentIndex,
                              onTap: () => onTap(i),
                            )
                          : _SideTab(
                              tab: tabs[i],
                              selected: i == currentIndex,
                              onTap: () => onTap(i),
                            ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _tabColor(bool selected) =>
    selected ? SunbulaColors.night : SunbulaColors.mute;

TextStyle _labelStyle(bool selected) => SunbulaType.tab.copyWith(
  color: _tabColor(selected),
  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
);

/// A side tab's icon, fading between its two colors.
class _TabIcon extends StatelessWidget {
  const _TabIcon(this.icon, {required this.selected});

  final IconData icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: _tabColor(selected)),
      duration: SunbulaMotion.of(context, SunbulaMotion.fast),
      curve: SunbulaMotion.enter,
      builder: (context, color, _) => Icon(icon, size: 22, color: color),
    );
  }
}

/// A tab's label, fading between its two colors and weights.
class _TabLabel extends StatelessWidget {
  const _TabLabel(this.label, {required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return AnimatedTextStyle(
      style: _labelStyle(selected),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      child: Text(label),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: child,
      ),
    );
  }
}

class _SideTab extends StatelessWidget {
  const _SideTab({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final MihrabTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // The band above the bar belongs to the content behind it.
        const SizedBox(height: MihrabTabBar.overhang),
        Expanded(
          child: _TabButton(
            label: tab.label,
            selected: selected,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(top: MihrabTabBar._tabTop),
              child: Column(
                children: [
                  _TabIcon(tab.icon, selected: selected),
                  const SizedBox(height: SunbulaSpace.xs),
                  _TabLabel(tab.label, selected: selected),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CenterTab extends StatelessWidget {
  const _CenterTab({
    required this.tab,
    required this.selected,
    required this.onTap,
  });

  final MihrabTab tab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _TabButton(
      label: tab.label,
      selected: selected,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(top: MihrabTabBar._outerRing),
        child: Column(
          children: [
            Container(
              width: MihrabTabBar._bubbleWidth,
              height: MihrabTabBar._bubbleHeight,
              decoration: const BoxDecoration(
                color: SunbulaColors.night,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(MihrabTabBar._bubbleWidth / 2),
                  bottom: Radius.circular(18),
                ),
                // Painted first to last: the drop shadow, then the pale-gold
                // ring, then the white ring just around the bubble.
                boxShadow: [
                  SunbulaShadows.bubble,
                  BoxShadow(
                    color: SunbulaColors.goldPale,
                    spreadRadius: MihrabTabBar._outerRing,
                  ),
                  BoxShadow(
                    color: SunbulaColors.surface,
                    spreadRadius: MihrabTabBar._innerRing,
                  ),
                ],
              ),
              child: Icon(tab.icon, size: 26, color: SunbulaColors.gold),
            ),
            const SizedBox(height: SunbulaSpace.xs),
            _TabLabel(tab.label, selected: selected),
          ],
        ),
      ),
    );
  }
}
