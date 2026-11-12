import 'package:flutter/material.dart';

import '../../../../core/design/icons.dart';
import '../../../../core/design/tokens.dart';
import '../../domain/role_set.dart';

/// One large card on the role chooser: the role's arch icon, the role, the
/// place and a hint, and an onward chevron.
class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.icon,
    required this.roleLabel,
    required this.entry,
    required this.onTap,
  });

  final IconData icon;
  final String roleLabel;
  final RoleEntry entry;
  final VoidCallback onTap;

  static const BorderRadius _radius = BorderRadius.all(
    Radius.circular(SunbulaRadius.sheet),
  );

  @override
  Widget build(BuildContext context) {
    // A parent's card is drawn light: the leaf tint with an emerald icon.
    final light = entry.role == AppRole.guardian;
    return Semantics(
      button: true,
      label: [
        roleLabel,
        entry.title,
        if (entry.hint.isNotEmpty) entry.hint,
      ].join('\n'),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: _radius,
          boxShadow: SunbulaShadows.card,
        ),
        child: Material(
          color: SunbulaColors.surface,
          shape: const RoundedRectangleBorder(
            borderRadius: _radius,
            side: BorderSide(color: SunbulaColors.rule),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(SunbulaSpace.lg),
              child: Row(
                children: [
                  _ArchTile(icon: icon, light: light),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          roleLabel,
                          style: SunbulaType.caption.copyWith(
                            color: SunbulaColors.mute,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          entry.title,
                          style: SunbulaType.cardTitle.copyWith(
                            color: SunbulaColors.night,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (entry.hint.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            entry.hint,
                            style: SunbulaType.small.copyWith(
                              color: SunbulaColors.mute,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: SunbulaSpace.sm),
                  const Icon(
                    SunbulaIcons.forward,
                    size: 20,
                    color: SunbulaColors.gold,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The role's icon in a small arch: deep green with gold, or [light].
class _ArchTile extends StatelessWidget {
  const _ArchTile({required this.icon, required this.light});

  final IconData icon;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 56,
      decoration: BoxDecoration(
        color: light ? SunbulaColors.leaf : SunbulaColors.night,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(26),
          bottom: Radius.circular(14),
        ),
      ),
      child: Icon(
        icon,
        size: 24,
        color: light ? SunbulaColors.emerald : SunbulaColors.gold,
      ),
    );
  }
}
