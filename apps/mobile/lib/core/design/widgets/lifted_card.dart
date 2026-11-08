import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/material.dart';

import '../tokens.dart';

/// The screen's most important item as a white card raised over the lower
/// edge of the `ArchedHeader` above it, such as the next student to recite.
///
/// Place it directly after the header in the same column or list. It draws
/// [overlap] points higher than its slot and takes up that much less space,
/// like a negative top margin; taps on the raised part reach the card.
class LiftedCard extends StatelessWidget {
  const LiftedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: SunbulaSpace.lg,
      vertical: 14,
    ),
  });

  /// How far the card rises over the header.
  static const double overlap = SunbulaSpace.liftOverlap;

  final Widget child;

  /// Space between the card's border and [child].
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return _RaisedBy(
      overlap: overlap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.gutter),
        // CSS shrinks the corner radius along with a negative spread, which
        // squares this shadow off; Flutter keeps the radius, so the shadow is
        // cast from a square box behind the rounded card.
        child: DecoratedBox(
          decoration: const BoxDecoration(boxShadow: SunbulaShadows.lifted),
          // A Container insets the child by the border as well as [padding].
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: SunbulaColors.surface,
              borderRadius: BorderRadius.circular(SunbulaRadius.card),
              border: Border.all(color: SunbulaColors.rule),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Lays out [child] [overlap] points above its own top edge and is that much
/// shorter than the child.
class _RaisedBy extends SingleChildRenderObjectWidget {
  const _RaisedBy({required this.overlap, required super.child});

  final double overlap;

  @override
  _RenderRaisedBy createRenderObject(BuildContext context) =>
      _RenderRaisedBy(overlap);

  @override
  void updateRenderObject(BuildContext context, _RenderRaisedBy renderObject) {
    renderObject.overlap = overlap;
  }
}

class _RenderRaisedBy extends RenderShiftedBox {
  _RenderRaisedBy(this._overlap) : super(null);

  double _overlap;
  double get overlap => _overlap;
  set overlap(double value) {
    if (value == _overlap) {
      return;
    }
    _overlap = value;
    markNeedsLayout();
  }

  double _shorten(double height) => math.max(0, height - _overlap);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _shorten(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _shorten(super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) {
      return constraints.smallest;
    }
    final childSize = child.getDryLayout(_childConstraints(constraints));
    return constraints.constrain(
      Size(childSize.width, _shorten(childSize.height)),
    );
  }

  /// The child spans the available width, like a block in the mockups, and
  /// may be up to [overlap] taller than this box's own maximum.
  BoxConstraints _childConstraints(BoxConstraints constraints) {
    return constraints.copyWith(
      minWidth: constraints.hasBoundedWidth
          ? constraints.maxWidth
          : constraints.minWidth,
      minHeight: constraints.minHeight + _overlap,
      maxHeight: constraints.maxHeight + _overlap,
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    (child.parentData! as BoxParentData).offset = Offset(0, -_overlap);
    size = constraints.constrain(
      Size(child.size.width, _shorten(child.size.height)),
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final bounds = Rect.fromLTRB(0, -_overlap, size.width, size.height);
    if (bounds.contains(position) &&
        hitTestChildren(result, position: position)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}
