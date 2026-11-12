import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../tokens.dart';

/// Screen loading (owner): the [ShimmerBlock]s under it are placeholder
/// shapes, and one slow, soft light tinted toward pale gold sweeps across
/// all of them together, in the reading direction. With reduced motion the
/// shapes are still.
///
/// Wrap the part of a screen that is loading, laid out like its real
/// content; the header stays real. For actions, use `ArchVeil` instead.
///
/// Screen readers hear "جارٍ التحميل" once for the whole region; the blocks
/// themselves say nothing.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  /// One sweep of the light.
  static const Duration period = Duration(milliseconds: 1600);

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: Shimmer.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _sweep.stop();
    } else if (!_sweep.isAnimating) {
      _sweep.repeat();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  RenderBox? _box() {
    final box = context.findRenderObject();
    return box is RenderBox && box.hasSize ? box : null;
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      label: AppLocalizations.of(context).feedbackLoading,
      child: _ShimmerScope(
        sweep: MediaQuery.disableAnimationsOf(context) ? null : _sweep,
        box: _box,
        rtl: Directionality.of(context) == TextDirection.rtl,
        child: widget.child,
      ),
    );
  }
}

class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({
    required this.sweep,
    required this.box,
    required this.rtl,
    required super.child,
  });

  /// The sweep's progress, or null when still.
  final Animation<double>? sweep;

  /// The shimmer's own box, which the light crosses.
  final RenderBox? Function() box;

  final bool rtl;

  static _ShimmerScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ShimmerScope>();

  @override
  bool updateShouldNotify(_ShimmerScope oldWidget) =>
      sweep != oldWidget.sweep || rtl != oldWidget.rtl;
}

/// One placeholder shape of a [Shimmer]: [height] tall, [width] wide (or as
/// wide as its slot), with rounded corners.
class ShimmerBlock extends LeafRenderObjectWidget {
  const ShimmerBlock({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  RenderObject createRenderObject(BuildContext context) {
    final scope = _ShimmerScope.maybeOf(context);
    return RenderShimmerBlock(
      width,
      height,
      radius,
      scope?.sweep,
      shimmerBox: scope?.box,
      rtl: scope?.rtl ?? true,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    RenderShimmerBlock renderObject,
  ) {
    final scope = _ShimmerScope.maybeOf(context);
    renderObject
      ..width = width
      ..height = height
      ..radius = radius
      ..sweep = scope?.sweep
      ..shimmerBox = scope?.box
      ..rtl = scope?.rtl ?? true;
  }
}

/// The render object of a [ShimmerBlock].
class RenderShimmerBlock extends RenderBox {
  RenderShimmerBlock(
    this._width,
    this._height,
    this._radius,
    this._sweep, {
    required this.shimmerBox,
    required this.rtl,
  });

  /// The light's width, as a share of the shimmer's width.
  static const double _band = 0.6;

  /// The light: pale gold at low opacity over the placeholder color.
  static final Color _light = SunbulaColors.goldPale.withValues(alpha: 0.55);

  double? _width;
  set width(double? value) {
    if (value != _width) {
      _width = value;
      markNeedsLayout();
    }
  }

  double _height;
  set height(double value) {
    if (value != _height) {
      _height = value;
      markNeedsLayout();
    }
  }

  double _radius;
  set radius(double value) {
    if (value != _radius) {
      _radius = value;
      markNeedsPaint();
    }
  }

  Animation<double>? _sweep;
  set sweep(Animation<double>? value) {
    if (value == _sweep) {
      return;
    }
    if (attached) {
      _sweep?.removeListener(markNeedsPaint);
      value?.addListener(markNeedsPaint);
    }
    _sweep = value;
    markNeedsPaint();
  }

  RenderBox? Function()? shimmerBox;
  bool rtl;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _sweep?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _sweep?.removeListener(markNeedsPaint);
    super.detach();
  }

  /// [width], or as wide as the slot when it has a bound (else nothing).
  Size _sizeFor(BoxConstraints constraints) => constraints.constrain(
    Size(
      _width ?? (constraints.hasBoundedWidth ? constraints.maxWidth : 0),
      _height,
    ),
  );

  @override
  void performLayout() => size = _sizeFor(constraints);

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeFor(constraints);

  @override
  double computeMinIntrinsicWidth(double height) => _width ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) => _width ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) => _height;

  @override
  double computeMaxIntrinsicHeight(double width) => _height;

  @override
  void paint(PaintingContext context, Offset offset) {
    final rect = offset & size;
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(_radius));
    final canvas = context.canvas;
    canvas.drawRRect(shape, Paint()..color = SunbulaColors.placeholder);
    final sweep = _sweep;
    final shimmer = shimmerBox?.call();
    if (sweep == null || shimmer == null || !shimmer.attached) {
      return;
    }
    // The light crosses the whole shimmer, so every block shares one band.
    final origin = localToGlobal(Offset.zero, ancestor: shimmer);
    final span = shimmer.size.width;
    final band = span * _band;
    final t = Curves.easeInOut.transform(sweep.value);
    final travel = -band + (span + band * 2) * t;
    final centre = rtl ? span - travel : travel;
    final left = offset.dx - origin.dx + centre - band / 2;
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          colors: [
            _light.withValues(alpha: 0),
            _light,
            _light.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromLTWH(left, rect.top, band, rect.height)),
    );
  }
}
