import 'package:flutter/material.dart';

import '../../../../core/design/icons.dart';
import '../../../../core/design/tokens.dart';
import '../../../../l10n/app_localizations.dart';

/// The back button of an arched header (the mockups' bordered square with a
/// pale-gold arrow), for the header's trailing slot. The tap target is 48 pt
/// around the 34 pt square.
class HeaderBackButton extends StatelessWidget {
  const HeaderBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).recordBack,
      excludeSemantics: true,
      child: InkWell(
        key: const ValueKey('header-back'),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: SunbulaColors.goldPale.withValues(alpha: 0.35),
                ),
              ),
              child: const SizedBox(
                width: 34,
                height: 34,
                child: Icon(
                  SunbulaIcons.back,
                  size: 17,
                  color: SunbulaColors.goldPale,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
