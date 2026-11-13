import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sheet_chrome.dart';
import '../../../l10n/app_localizations.dart';

/// "تجاهل هذا التسميع؟": asked before leaving a recitation that has
/// progress. It pops with true to discard and false to keep going.
class DiscardSheet extends StatelessWidget {
  const DiscardSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, SunbulaSpace.md, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetGrab(),
            Semantics(
              header: true,
              child: Text(
                l10n.recitationDiscardTitle,
                textAlign: TextAlign.center,
                style: SunbulaType.cardTitle.copyWith(
                  color: SunbulaColors.night,
                ),
              ),
            ),
            const SizedBox(height: SunbulaSpace.lg),
            PrimaryButton(
              label: l10n.recitationKeepGoing,
              expanded: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            const SizedBox(height: SunbulaSpace.sm),
            OutlineButton(
              label: l10n.recitationDiscard,
              expanded: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }
}
