import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sheet_chrome.dart';
import '../../../l10n/app_localizations.dart';

/// "إعادة فتح الجلسة؟": asked before an ended class becomes editable again.
/// It pops with true to reopen and false to leave it ended.
class ReopenSessionSheet extends StatelessWidget {
  const ReopenSessionSheet({super.key});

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
                l10n.classReopenTitle,
                textAlign: TextAlign.center,
                style: SunbulaType.cardTitle.copyWith(
                  color: SunbulaColors.night,
                ),
              ),
            ),
            const SizedBox(height: SunbulaSpace.xs),
            Text(
              l10n.classReopenBody,
              textAlign: TextAlign.center,
              style: SunbulaType.label.copyWith(color: SunbulaColors.mute),
            ),
            const SizedBox(height: SunbulaSpace.lg),
            PrimaryButton(
              label: l10n.classReopenSession,
              expanded: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: SunbulaSpace.sm),
            OutlineButton(
              label: l10n.classReopenCancel,
              expanded: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
