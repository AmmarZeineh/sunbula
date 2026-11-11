import 'package:flutter/material.dart';

import '../tokens.dart';

/// A control of an arched header (the mockups' bordered square with a
/// pale-gold icon), for the header's trailing slot. The tap target is 48 pt
/// around the 34 pt square; [label] is what a screen reader says.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                border: Border.all(
                  color: SunbulaColors.goldPale.withValues(alpha: 0.35),
                ),
              ),
              child: SizedBox(
                width: 34,
                height: 34,
                child: Icon(icon, size: 17, color: SunbulaColors.goldPale),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
