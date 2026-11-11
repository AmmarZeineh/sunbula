import 'package:flutter/material.dart';

import '../../../../core/design/feedback/stale_data_banner.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/design/widgets/lifted_card.dart';
import '../../../../core/design/widgets/raised_by.dart';

/// The compact "no connection" card (option C of `m-noconn.html`) raised over
/// the header, for a record shown from the phone's copy. [liftedCardFollows]
/// leaves room for the lifted card under it, which rises over its own slot.
class RecordStaleBanner extends StatelessWidget {
  const RecordStaleBanner({
    super.key,
    required this.onRefresh,
    this.liftedCardFollows = false,
  });

  final Future<void> Function() onRefresh;
  final bool liftedCardFollows;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        RaisedBy(
          overlap: LiftedCard.overlap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SunbulaSpace.gutter,
            ),
            child: StaleDataBanner(onRefresh: onRefresh),
          ),
        ),
        SizedBox(
          height:
              SunbulaSpace.md + (liftedCardFollows ? LiftedCard.overlap : 0),
        ),
      ],
    );
  }
}
