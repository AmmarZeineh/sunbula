import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/design/widgets/arched_band.dart';

/// The role chooser's header: a greeting, the person's [name] and a
/// question, on the arched band.
class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({
    super.key,
    required this.greeting,
    required this.name,
    required this.question,
  });

  final String greeting;

  /// Null until someone names the account.
  final String? name;
  final String question;

  /// How far the role cards rise over the band's lower edge.
  static const double overlap = 46;

  @override
  Widget build(BuildContext context) {
    final name = this.name;
    return ArchedBand(
      widthFactor: 2.6,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          SunbulaSpace.xxl,
          MediaQuery.paddingOf(context).top + 26,
          SunbulaSpace.xxl,
          70,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              greeting,
              style: SunbulaType.body.copyWith(color: SunbulaColors.goldPale),
            ),
            if (name != null) ...[
              const SizedBox(height: SunbulaSpace.xs),
              Semantics(
                header: true,
                child: Text(
                  name,
                  style: SunbulaType.greeting.copyWith(
                    color: SunbulaColors.ivory,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              question,
              style: SunbulaType.body.copyWith(
                color: SunbulaColors.ivory.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
