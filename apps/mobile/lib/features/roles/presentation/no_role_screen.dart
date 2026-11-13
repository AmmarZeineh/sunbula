import 'package:flutter/material.dart';

import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../l10n/app_localizations.dart';

/// For an account that is signed in but has no role in the app any more,
/// such as a teacher whose circle went to someone else. The session is kept
/// (records may still wait to be sent); the only way on is signing out, which
/// is refused while records are unsent.
class NoRoleScreen extends StatelessWidget {
  const NoRoleScreen({
    super.key,
    required this.name,
    required this.signOutBlocked,
    required this.onSignOut,
  });

  final String? name;

  /// Sign-out was refused because records are unsent.
  final bool signOutBlocked;

  /// Signs out; completes once that is done, or refused. The arch veil
  /// shows meanwhile.
  final Future<void> Function() onSignOut;

  Future<void> _signOut(BuildContext context) async {
    if (ArchVeil.isUp(context)) {
      return;
    }
    await ArchVeil.run(
      context,
      onSignOut(),
      AppLocalizations.of(context).accountSigningOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ArchedHeader(title: name ?? l10n.appTitle),
          const SizedBox(height: SunbulaSpace.md),
          EmptyState(
            icon: SunbulaIcons.person,
            title: l10n.noRoleTitle,
            body: l10n.noRoleBody,
            action: Column(
              children: [
                PrimaryButton(
                  label: l10n.accountSignOut,
                  tone: PrimaryButtonTone.night,
                  onPressed: () => _signOut(context),
                ),
                if (signOutBlocked)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.accountSignOutBlocked,
                      style: SunbulaType.caption.copyWith(
                        color: SunbulaColors.rose,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
