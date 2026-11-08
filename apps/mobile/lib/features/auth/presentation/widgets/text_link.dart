import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';

/// A centered emerald text action, such as وصلني رمز دعوة, with a full-size
/// tap target.
class TextLink extends StatelessWidget {
  const TextLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: SunbulaColors.emerald,
          textStyle: SunbulaType.label,
          padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.md),
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}
