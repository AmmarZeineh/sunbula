import 'package:flutter/material.dart';

import '../tokens.dart';

/// A quiet section title above a list, with an optional [trailing] note such
/// as a count, formatted by the caller.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SunbulaSpace.xl,
        18,
        SunbulaSpace.xl,
        6,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: SunbulaType.labelStrong.copyWith(
                  color: SunbulaColors.ink,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: SunbulaSpace.md),
            Text(
              trailing,
              style: SunbulaType.label.copyWith(color: SunbulaColors.mute),
            ),
          ],
        ],
      ),
    );
  }
}
