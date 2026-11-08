import 'package:flutter/material.dart';

import '../tokens.dart';

/// The filled emerald button for a screen's main action.
///
/// It hugs its label unless [expanded], which fills the width with a taller
/// button. The tap target is at least 48 pt either way. A null [onPressed]
/// disables it.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: SunbulaColors.emerald,
        foregroundColor: SunbulaColors.surface,
        disabledBackgroundColor: SunbulaColors.leaf,
        disabledForegroundColor: SunbulaColors.mute,
        textStyle: expanded ? SunbulaType.buttonLarge : SunbulaType.button,
        padding: expanded
            ? const EdgeInsets.all(14)
            : const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            expanded ? SunbulaRadius.field : SunbulaRadius.button,
          ),
        ),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
