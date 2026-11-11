import 'package:flutter/material.dart';

import '../tokens.dart';
import 'arched_band.dart';

export 'arched_band.dart' show ArchedHeaderPatternPainter;

/// The signature header: a deep-green band with a faint gold pattern of
/// 8-point stars and an arched lower edge.
///
/// It holds the screen [title], an optional [subtitle] line, an optional
/// [leading] mark before them, a [trailing]
/// control on the left (in right-to-left) and the screen's context
/// [children] below, such as the offline pill. Children are laid out in a
/// column 12 pt under the title and carry their own spacing between them.
///
/// The header pads itself below the status bar and sets light status bar
/// icons. Follow it with a `LiftedCard` to raise the screen's key item over
/// its edge.
class ArchedHeader extends StatelessWidget {
  const ArchedHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.children = const [],
  });

  final String title;
  final String? subtitle;

  /// Before the title (on the right in right-to-left), such as the
  /// account's monogram.
  final Widget? leading;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final trailing = this.trailing;
    final leading = this.leading;
    final topInset = MediaQuery.paddingOf(context).top;
    return ArchedBand(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          SunbulaSpace.headerGutter,
          topInset + _contentTop,
          SunbulaSpace.headerGutter,
          _contentBottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: leading == null
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                if (leading != null) ...[
                  leading,
                  const SizedBox(width: SunbulaSpace.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          style: SunbulaType.headerTitle.copyWith(
                            color: SunbulaColors.ivory,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: SunbulaSpace.xxs),
                          child: Text(
                            subtitle,
                            style: SunbulaType.label.copyWith(
                              color: SunbulaColors.ivory.withValues(
                                alpha: 0.72,
                              ),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: SunbulaSpace.md),
                  trailing,
                ],
              ],
            ),
            if (children.isNotEmpty) ...[
              const SizedBox(height: SunbulaSpace.md),
              ...children,
            ],
          ],
        ),
      ),
    );
  }

  /// Space between the status bar and the title.
  static const double _contentTop = 18;

  /// Space under the content, which the arch and a lifted card cut into.
  static const double _contentBottom = 34;
}
