import 'package:flutter/material.dart';

import '../motion/press_scale.dart';
import '../tokens.dart';

/// An outlined button for secondary actions.
///
/// The default is the deep-green outline for actions such as ending a
/// session; [expanded] fills the width. [OutlineButton.compact] is the small
/// emerald action at the end of a list row. The tap target is at least 48 pt.
/// A null [onPressed] disables it. It gives a little under the finger while
/// pressed.
class OutlineButton extends StatelessWidget {
  const OutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.expanded = false,
  }) : compact = false;

  const OutlineButton.compact({
    super.key,
    required this.label,
    required this.onPressed,
  }) : compact = true,
       expanded = false;

  final String label;
  final VoidCallback? onPressed;
  final bool expanded;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = compact ? SunbulaColors.emerald : SunbulaColors.night;
    final button = PressScale(
      enabled: onPressed != null,
      child: OutlinedButton(
        onPressed: onPressed,
        style:
            OutlinedButton.styleFrom(
              foregroundColor: color,
              disabledForegroundColor: SunbulaColors.mute,
              textStyle: compact ? SunbulaType.buttonSmall : SunbulaType.button,
              padding: compact
                  ? const EdgeInsets.symmetric(horizontal: 11, vertical: 6)
                  : const EdgeInsets.all(13),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.padded,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  compact ? SunbulaRadius.chip : SunbulaRadius.field,
                ),
              ),
            ).copyWith(
              side: WidgetStateProperty.resolveWith(
                (states) => BorderSide(
                  color: states.contains(WidgetState.disabled)
                      ? SunbulaColors.rule
                      : color,
                  width: compact ? 1 : 1.5,
                ),
              ),
            ),
        child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
