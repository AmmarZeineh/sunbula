import 'package:flutter/material.dart';

import '../../../../core/design/feedback/shimmer.dart';
import '../../../../core/design/feedback/shimmer_layouts.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/design/widgets/lifted_card.dart';

/// A record screen while it loads, in the shape of its layout: the lifted
/// card of progress (or today's recitation) and the rows under it. Fill the
/// space under the screen's real header with it.
class RecordShimmer extends StatelessWidget {
  const RecordShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Shimmer(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            LiftedCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBlock(width: 120, height: 28),
                  SizedBox(height: SunbulaSpace.md),
                  ShimmerBlock(height: 8, radius: 9),
                  SizedBox(height: SunbulaSpace.sm),
                  ShimmerBlock(width: 180, height: 10),
                ],
              ),
            ),
            SizedBox(height: SunbulaSpace.xl),
            ShimmerRows(),
          ],
        ),
      ),
    );
  }
}
