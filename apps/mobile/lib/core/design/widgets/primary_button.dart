import 'package:flutter/material.dart';

import '../motion/press_scale.dart';
import '../tokens.dart';

/// The colors of a [PrimaryButton].
enum PrimaryButtonTone {
  /// Emerald, for actions within a screen, such as starting a recitation.
  emerald,

  /// Deep green, for the closing action of a form, such as signing in.
  night,
}

/// The filled button for a screen's main action.
///
/// It hugs its label unless [expanded], which fills the width with a taller
/// button. The tap target is at least 48 pt either way. A null [onPressed]
/// disables it. It gives a little under the finger while pressed.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.expanded = false,
    this.tone = PrimaryButtonTone.emerald,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expanded;
  final PrimaryButtonTone tone;

  @override
  Widget build(BuildContext context) {
    final button = PressScale(
      enabled: onPressed != null,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: switch (tone) {
            PrimaryButtonTone.emerald => SunbulaColors.emerald,
            PrimaryButtonTone.night => SunbulaColors.night,
          },
          foregroundColor: switch (tone) {
            PrimaryButtonTone.emerald => SunbulaColors.surface,
            PrimaryButtonTone.night => SunbulaColors.ivory,
          },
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
      ),
    );
    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}
