import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';

/// A section title with a tappable [linkLabel] at its end ("الكل"), laid out
/// like `SectionHeader`. The link's tap target is 48 pt tall.
class SectionLinkHeader extends StatelessWidget {
  const SectionLinkHeader({
    super.key,
    required this.title,
    this.linkLabel,
    this.onLink,
  });

  final String title;

  /// Null for a header with no link.
  final String? linkLabel;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    final linkLabel = this.linkLabel;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        SunbulaSpace.xl,
        6,
        SunbulaSpace.md,
        0,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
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
            if (linkLabel != null)
              Semantics(
                button: true,
                child: InkWell(
                  onTap: onLink,
                  borderRadius: BorderRadius.circular(SunbulaRadius.chip),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 48,
                      minWidth: 48,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SunbulaSpace.sm,
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          linkLabel,
                          style: SunbulaType.label.copyWith(
                            color: SunbulaColors.mute,
                          ),
                          maxLines: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
