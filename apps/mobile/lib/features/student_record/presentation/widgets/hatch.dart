import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';

/// Gold diagonal stripes on pale gold: what comes from the paper sheet
/// (`repeating-linear-gradient(-45deg, gold 0 2px, gold-pale 2px 5px)` in the
/// mockups).
class HatchPainter extends CustomPainter {
  const HatchPainter();

  /// The gradient's period across the stripes, and the stripe's share of it.
  static const double _period = 5;
  static const double _stripe = 2;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = SunbulaColors.goldPale);
    final line = Paint()
      ..color = SunbulaColors.gold
      ..strokeWidth = _stripe
      ..style = PaintingStyle.stroke;
    // Stripes run up-left to down-right ("-45deg" gradient): lines of
    // x - y = c, [_period] apart across their normal.
    const step = _period * 1.4142135623730951;
    for (var c = -size.height; c < size.width + size.height; c += step) {
      canvas.drawLine(Offset(c, 0), Offset(c + size.height, size.height), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(HatchPainter oldDelegate) => false;
}

/// A box filled with the hatch.
class Hatch extends StatelessWidget {
  const Hatch({super.key, this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: const CustomPaint(painter: HatchPainter()),
  );
}
