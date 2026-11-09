import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../tokens.dart';

/// The arch veil itself (L3 in `m-feedback.html`): the screen dimmed to deep
/// green, the app's arch drawing itself in gold, again and again, over the
/// "جارٍ …" [label]. With reduced motion the arch is drawn and still.
///
/// Shown by `SunbulaFeedbackHost`; screens use `ArchVeil`.
class ArchVeilView extends StatefulWidget {
  const ArchVeilView({super.key, required this.label});

  final String label;

  /// One drawing of the arch, in and out (CSS `animation: draw 2s`).
  static const Duration cycle = Duration(seconds: 2);

  @override
  State<ArchVeilView> createState() => _ArchVeilViewState();
}

class _ArchVeilViewState extends State<ArchVeilView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _draw = AnimationController(
    vsync: this,
    duration: ArchVeilView.cycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _draw.stop();
    } else if (!_draw.isAnimating) {
      _draw.repeat();
    }
  }

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2),
        child: ColoredBox(
          color: SunbulaColors.night.withValues(alpha: 0.86),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomPaint(
                  size: const Size(64, 72),
                  painter: _ArchPainter(still ? null : _draw),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SunbulaSpace.xxl,
                  ),
                  child: Text(
                    widget.label,
                    style: SunbulaType.body.copyWith(
                      color: SunbulaColors.goldPale,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The veil layer of `SunbulaFeedbackHost`: fades the veil in while [label]
/// is set and out when it is cleared. While shown it takes every tap and
/// hides the screen below from screen readers.
class ArchVeilLayer extends StatefulWidget {
  const ArchVeilLayer({super.key, required this.label});

  /// The veil's line, or null for no veil.
  final String? label;

  static const Duration fade = Duration(milliseconds: 200);

  @override
  State<ArchVeilLayer> createState() => _ArchVeilLayerState();
}

class _ArchVeilLayerState extends State<ArchVeilLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: ArchVeilLayer.fade,
    value: widget.label == null ? 0 : 1,
  );

  /// The label shown, kept while the veil fades out.
  String? _shownLabel;

  @override
  void initState() {
    super.initState();
    _shownLabel = widget.label;
    _fade.addStatusListener((_) => setState(() {}));
  }

  @override
  void didUpdateWidget(ArchVeilLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final label = widget.label;
    final still = MediaQuery.disableAnimationsOf(context);
    if (label != null) {
      _shownLabel = label;
      still ? _fade.value = 1 : _fade.forward();
    } else if (oldWidget.label != null) {
      still ? _fade.value = 0 : _fade.reverse();
    }
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = _shownLabel;
    if (_fade.isDismissed || label == null) {
      return const SizedBox.shrink();
    }
    final blocking = widget.label != null;
    return IgnorePointer(
      ignoring: !blocking,
      child: AbsorbPointer(
        child: BlockSemantics(
          blocking: blocking,
          child: Semantics(
            liveRegion: true,
            label: label,
            child: ExcludeSemantics(
              child: FadeTransition(
                opacity: _fade,
                // Above the navigator, so no page gives its text defaults.
                child: Material(
                  type: MaterialType.transparency,
                  child: ArchVeilView(label: label),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The arch of `m-feedback.html`, in a 64 × 72 box: the outer arch in gold
/// and the inner one in pale gold, each drawn with the mockup's dash
/// animation (`stroke-dasharray` 240 and 90, the inner one 0.4 s later).
class _ArchPainter extends CustomPainter {
  _ArchPainter(this.animation) : super(repaint: animation);

  /// The cycle's progress, or null for the arch drawn and still.
  final Animation<double>? animation;

  static const double _outerDash = 240;
  static const double _innerDash = 90;

  /// The inner arch's delay, as a share of the cycle (0.4 s of 2 s).
  static const double _innerDelay = 0.2;

  static final Path _outer = Path()
    ..moveTo(6, 70)
    ..lineTo(6, 32)
    ..arcToPoint(const Offset(58, 32), radius: const Radius.circular(26))
    ..lineTo(58, 70)
    ..close();

  static final Path _inner = Path()
    ..moveTo(22, 70)
    ..lineTo(22, 50)
    ..arcToPoint(const Offset(42, 50), radius: const Radius.circular(10))
    ..lineTo(42, 70);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64, size.height / 72);
    final progress = animation?.value;
    _stroke(
      canvas,
      _outer,
      dash: _outerDash,
      offset: progress == null ? 0 : _dashOffset(progress),
      paint: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = SunbulaColors.gold,
    );
    _stroke(
      canvas,
      _inner,
      dash: _innerDash,
      offset: progress == null ? 0 : _dashOffset((progress - _innerDelay) % 1),
      paint: Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = SunbulaColors.goldPale.withValues(alpha: 0.6),
    );
  }

  /// The CSS `stroke-dashoffset` at [progress] of the `draw` keyframes:
  /// 240 at 0%, 0 at 55% and -240 at 100%, eased in and out between them.
  static double _dashOffset(double progress) {
    const turn = 0.55;
    if (progress < turn) {
      return ui.lerpDouble(
        240,
        0,
        Curves.easeInOut.transform(progress / turn),
      )!;
    }
    return ui.lerpDouble(
      0,
      -240,
      Curves.easeInOut.transform((progress - turn) / (1 - turn)),
    )!;
  }

  /// Strokes the parts of [path] a CSS dash pattern of [dash] on, [dash]
  /// off, shifted by [offset], would show.
  static void _stroke(
    Canvas canvas,
    Path path, {
    required double dash,
    required double offset,
    required Paint paint,
  }) {
    final period = dash * 2;
    for (final metric in path.computeMetrics()) {
      final length = metric.length;
      final first = ((offset - dash) / period).floor();
      final last = ((length + offset) / period).ceil();
      for (var k = first; k <= last; k++) {
        final start = math.max(0.0, k * period - offset);
        final end = math.min(length, k * period - offset + dash);
        if (end > start) {
          canvas.drawPath(metric.extractPath(start, end), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_ArchPainter oldDelegate) =>
      oldDelegate.animation != animation;
}
