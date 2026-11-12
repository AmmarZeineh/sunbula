import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens.dart';

/// The deep-green band behind every header: a faint gold pattern of 8-point
/// stars and an arched lower edge. It sets light status bar icons.
///
/// [widthFactor] is how many band widths the arch's ellipse spans: the
/// mockups' `ellipse(120% …)` is 2.4, and a wider ellipse is a flatter arch.
/// [child] lays out the content, including its own status bar padding.
class ArchedBand extends StatelessWidget {
  const ArchedBand({super.key, required this.child, this.widthFactor = 2.4});

  final Widget child;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipPath(
        clipper: _ArchClipper(widthFactor),
        child: ColoredBox(
          color: SunbulaColors.night,
          child: CustomPaint(
            painter: const ArchedHeaderPatternPainter(),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The mockups' `clip-path: ellipse(W% 100% at 50% 0%)`: an ellipse centered
/// on the top edge, [widthFactor] widths wide and 2 heights tall.
class _ArchClipper extends CustomClipper<Path> {
  const _ArchClipper(this.widthFactor);

  final double widthFactor;

  @override
  Path getClip(Size size) {
    return Path()..addOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, 0),
        width: size.width * widthFactor,
        height: size.height * 2,
      ),
    );
  }

  @override
  bool shouldReclip(_ArchClipper oldClipper) =>
      oldClipper.widthFactor != widthFactor;
}

/// Tiles the band with 8-point stars (two overlapping squares around a small
/// circle) in gold at 13% opacity, as in the mockups' 44 pt pattern tile.
class ArchedHeaderPatternPainter extends CustomPainter {
  const ArchedHeaderPatternPainter();

  static const double tile = 44;
  static const double _halfSquare = 10;
  static const double _circleRadius = 4;
  static const double opacity = 0.13;

  @override
  void paint(Canvas canvas, Size size) {
    final diagonal = _halfSquare * math.sqrt2;
    final path = Path();
    for (var y = 0.0; y < size.height; y += tile) {
      for (var x = 0.0; x < size.width; x += tile) {
        final c = Offset(x + tile / 2, y + tile / 2);
        path
          ..addRect(
            Rect.fromCenter(
              center: c,
              width: _halfSquare * 2,
              height: _halfSquare * 2,
            ),
          )
          ..addPolygon([
            c.translate(0, -diagonal),
            c.translate(diagonal, 0),
            c.translate(0, diagonal),
            c.translate(-diagonal, 0),
          ], true)
          ..addOval(Rect.fromCircle(center: c, radius: _circleRadius));
      }
    }
    // One stroke for the whole pattern, so crossings do not darken.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = SunbulaColors.gold.withValues(alpha: opacity),
    );
  }

  @override
  bool shouldRepaint(ArchedHeaderPatternPainter oldDelegate) => false;
}
