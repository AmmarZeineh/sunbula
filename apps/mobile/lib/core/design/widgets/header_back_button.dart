import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../icons.dart';
import 'header_icon_button.dart';

/// The back button of an arched header, for the header's trailing slot.
class HeaderBackButton extends StatelessWidget {
  const HeaderBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return HeaderIconButton(
      key: const ValueKey('header-back'),
      icon: SunbulaIcons.back,
      label: AppLocalizations.of(context).recordBack,
      onPressed: onPressed,
    );
  }
}
