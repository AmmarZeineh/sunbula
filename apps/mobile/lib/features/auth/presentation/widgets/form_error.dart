import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';

/// Why the form could not be sent, in rose above its button. Announced to
/// screen readers when it appears.
class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        liveRegion: true,
        child: Text(
          message,
          style: SunbulaType.small.copyWith(color: SunbulaColors.rose),
        ),
      ),
    );
  }
}
