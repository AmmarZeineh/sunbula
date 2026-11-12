import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import '../tokens.dart';

/// A calm empty screen body (`m-last.html`): a dashed gold arch around an
/// [icon], a [title], a [body] line, and an optional [action] below them.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final action = this.action;
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 14, 30, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 64,
            height: 72,
            child: CustomPaint(
              painter: const _DashedArchPainter(),
              child: Icon(icon, size: 30, color: SunbulaColors.gold),
            ),
          ),
          const SizedBox(height: 14),
          Semantics(
            header: true,
            child: Text(
              title,
              style: SunbulaType.formTitle.copyWith(
                color: SunbulaColors.night,
                fontSize: 19,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: SunbulaSpace.xs),
          Text(
            body,
            style: SunbulaType.label.copyWith(
              color: SunbulaColors.mute,
              height: 1.8,
            ),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...[const SizedBox(height: 10), action],
        ],
      ),
    );
  }
}

/// The mockup's `border: 1.5px dashed` arch: CSS radii 42/42/20/20 on a
/// 64×72 box, scaled down to fit as CSS does (×64/84).
class _DashedArchPainter extends CustomPainter {
  const _DashedArchPainter();

  static const double _dash = 4.5;
  static const double _gap = 3;

  @override
  void paint(Canvas canvas, Size size) {
    const scale = 64 / 84;
    final top = Radius.circular(42 * scale);
    final bottom = Radius.circular(20 * scale);
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          (Offset.zero & size).deflate(0.75),
          topLeft: top,
          topRight: top,
          bottomLeft: bottom,
          bottomRight: bottom,
        ),
      );
    final dashed = Path();
    for (final PathMetric metric in outline.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += _dash + _gap) {
        dashed.addPath(metric.extractPath(d, d + _dash), Offset.zero);
      }
    }
    canvas.drawPath(
      dashed,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = SunbulaColors.gold,
    );
  }

  @override
  bool shouldRepaint(_DashedArchPainter oldDelegate) => false;
}
