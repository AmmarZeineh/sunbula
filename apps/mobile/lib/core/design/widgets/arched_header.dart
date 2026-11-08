import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens.dart';

/// The signature header: a deep-green band with a faint gold pattern of
/// 8-point stars and an arched lower edge.
///
/// It holds the screen [title], an optional [subtitle] line, a [trailing]
/// control on the left (in right-to-left) and the screen's context
/// [children] below, such as the offline pill. Children are laid out in a
/// column 12 pt under the title and carry their own spacing between them.
///
/// The header pads itself below the status bar and sets light status bar
/// icons. Follow it with a `LiftedCard` to raise the screen's key item over
/// its edge.
class ArchedHeader extends StatelessWidget {
  const ArchedHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.children = const [],
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final trailing = this.trailing;
    final topInset = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipPath(
        clipper: const _ArchClipper(),
        child: ColoredBox(
          color: SunbulaColors.night,
          child: CustomPaint(
            painter: const ArchedHeaderPatternPainter(),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                SunbulaSpace.headerGutter,
                topInset + _contentTop,
                SunbulaSpace.headerGutter,
                _contentBottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                title,
                                style: SunbulaType.headerTitle.copyWith(
                                  color: SunbulaColors.ivory,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (subtitle != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: SunbulaSpace.xxs,
                                ),
                                child: Text(
                                  subtitle,
                                  style: SunbulaType.label.copyWith(
                                    color: SunbulaColors.ivory.withValues(
                                      alpha: 0.72,
                                    ),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (trailing != null) ...[
                        const SizedBox(width: SunbulaSpace.md),
                        trailing,
                      ],
                    ],
                  ),
                  if (children.isNotEmpty) ...[
                    const SizedBox(height: SunbulaSpace.md),
                    ...children,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Space between the status bar and the title.
  static const double _contentTop = 18;

  /// Space under the content, which the arch and a lifted card cut into.
  static const double _contentBottom = 34;
}

/// The mockups' `clip-path: ellipse(120% 100% at 50% 0%)`: an ellipse
/// centered on the top edge, 2.4 widths wide and 2 heights tall, so the lower
/// corners curve away by about 9% of the height.
class _ArchClipper extends CustomClipper<Path> {
  const _ArchClipper();

  @override
  Path getClip(Size size) {
    return Path()..addOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, 0),
        width: size.width * 2.4,
        height: size.height * 2,
      ),
    );
  }

  @override
  bool shouldReclip(_ArchClipper oldClipper) => false;
}

/// Tiles the header with 8-point stars (two overlapping squares around a small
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
