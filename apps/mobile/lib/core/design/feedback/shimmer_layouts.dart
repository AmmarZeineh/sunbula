import 'package:flutter/widgets.dart';

import '../tokens.dart';
import '../widgets/lifted_card.dart';
import 'shimmer.dart';

/// [count] list rows as placeholders: a monogram tile and two lines of text
/// each, between hairlines, like a list of students or circles. Put it under
/// a [Shimmer].
class ShimmerRows extends StatelessWidget {
  const ShimmerRows({super.key, this.count = 3});

  final int count;

  /// The two lines' widths, as shares of the row, varied row by row.
  static const List<(double, double)> _lines = [
    (0.50, 0.32),
    (0.42, 0.28),
    (0.46, 0.30),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.gutter),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            DecoratedBox(
              decoration: BoxDecoration(
                border: i == count - 1
                    ? null
                    : const Border(
                        bottom: BorderSide(color: SunbulaColors.rule),
                      ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 4,
                ),
                child: Row(
                  children: [
                    const ShimmerBlock(width: 40, height: 40, radius: 13),
                    const SizedBox(width: SunbulaSpace.md),
                    Expanded(
                      child: _Lines(
                        first: _lines[i % _lines.length].$1,
                        second: _lines[i % _lines.length].$2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The screen's lifted card as a placeholder, such as the next student: a
/// monogram tile, three lines and a button. Put it right after the header,
/// under a [Shimmer], as the real `LiftedCard` would be.
class ShimmerLiftedCard extends StatelessWidget {
  const ShimmerLiftedCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const LiftedCard(
      child: Row(
        children: [
          ShimmerBlock(width: 44, height: 44, radius: 14),
          SizedBox(width: SunbulaSpace.md),
          Expanded(child: _Lines(first: 0.62, second: 0.40, label: 0.30)),
          SizedBox(width: SunbulaSpace.md),
          ShimmerBlock(width: 84, height: 40, radius: SunbulaRadius.button),
        ],
      ),
    );
  }
}

/// Lines of text as placeholders, start-aligned: an optional small [label]
/// line above a name line ([first]) and a detail line ([second]), each a
/// share of the width.
class _Lines extends StatelessWidget {
  const _Lines({required this.first, required this.second, this.label});

  final double first;
  final double second;
  final double? label;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          _Line(share: label, height: 9),
          const SizedBox(height: 6),
        ],
        _Line(share: first, height: 11),
        const SizedBox(height: 6),
        _Line(share: second, height: 9),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.share, required this.height});

  final double share;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: share,
      child: ShimmerBlock(height: height),
    );
  }
}
