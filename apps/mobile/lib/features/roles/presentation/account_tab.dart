import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/role_set.dart';
import 'role_labels.dart';

/// حسابي, for now: switching role (only with more than one) and signing out.
/// The full account screen comes with the manager area.
class AccountTab extends StatelessWidget {
  const AccountTab({
    super.key,
    required this.name,
    required this.entry,
    required this.canSwitchRole,
    required this.signOutBlocked,
    required this.onSwitchRole,
    required this.onSignOut,
  });

  final String? name;
  final RoleEntry entry;
  final bool canSwitchRole;

  /// Sign-out was refused because records are unsent.
  final bool signOutBlocked;
  final VoidCallback onSwitchRole;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ArchedHeader(title: name ?? l10n.tabAccount),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            SunbulaSpace.gutter,
            SunbulaSpace.md,
            SunbulaSpace.gutter,
            0,
          ),
          child: Material(
            color: SunbulaColors.surface,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(
                Radius.circular(SunbulaRadius.menu),
              ),
              side: BorderSide(color: SunbulaColors.rule),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                if (canSwitchRole) ...[
                  _MenuRow(
                    label: l10n.accountSwitchRole,
                    trailing: l10n.accountCurrentRole(
                      roleLabel(l10n, entry.role),
                      entry.title,
                    ),
                    onTap: onSwitchRole,
                  ),
                  const Divider(),
                ],
                _MenuRow(
                  label: l10n.accountSignOut,
                  labelColor: signOutBlocked
                      ? SunbulaColors.mute
                      : SunbulaColors.ink,
                  trailing: signOutBlocked ? l10n.accountSignOutBlocked : null,
                  trailingColor: SunbulaColors.rose,
                  onTap: onSignOut,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    required this.onTap,
    this.trailing,
    this.labelColor = SunbulaColors.ink,
    this.trailingColor = SunbulaColors.mute,
  });

  final String label;
  final String? trailing;
  final Color labelColor;
  final Color trailingColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Text(label, style: SunbulaType.body.copyWith(color: labelColor)),
              if (trailing != null) ...[
                const SizedBox(width: SunbulaSpace.md),
                Expanded(
                  child: Text(
                    trailing,
                    style: SunbulaType.caption.copyWith(color: trailingColor),
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
