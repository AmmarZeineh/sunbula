import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays out [child] [overlap] points above its own top edge and is that much
/// shorter than the child, like a negative top margin: placed after an arched
/// header, the child rises over the header's lower edge. Taps on the raised
/// part reach the child when every ancestor's box covers that part: keep the
/// header and this in one Column, not as separate ListView children (a list
/// wraps each in a repaint boundary that cuts those taps off).
class RaisedBy extends SingleChildRenderObjectWidget {
  const RaisedBy({super.key, required this.overlap, required super.child});

  final double overlap;

  @override
  RenderRaisedBy createRenderObject(BuildContext context) =>
      RenderRaisedBy(overlap);

  @override
  void updateRenderObject(BuildContext context, RenderRaisedBy renderObject) {
    renderObject.overlap = overlap;
  }
}

/// The render object of [RaisedBy].
class RenderRaisedBy extends RenderShiftedBox {
  RenderRaisedBy(this._overlap) : super(null);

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
