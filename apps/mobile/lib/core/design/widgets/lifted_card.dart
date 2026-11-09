import 'package:flutter/material.dart';

import '../tokens.dart';
import 'raised_by.dart';

/// The screen's most important item as a white card raised over the lower
/// edge of the `ArchedHeader` above it, such as the next student to recite.
///
/// Place it directly after the header in the same Column. It draws [overlap]
/// points higher than its slot and takes up that much less space, like a
/// negative top margin; taps on the raised part reach the card. Not as a
/// direct child of a ListView: the list wraps each child in a repaint
/// boundary, and taps outside that boundary's box never reach the card.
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
    return RaisedBy(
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
