import 'package:flutter/widgets.dart';

import '../motion/sunbula_reveal.dart';
import '../tokens.dart';

/// The rose state of a Sunbula input (`SunbulaTextField`, the invite code
/// boxes): a rose border, and [message] under the field when there is one.
///
/// A check made on the phone (`Validators`) gives its message; a refusal by
/// the server marks the field without one, since the snackbar says why.
@immutable
class FieldError {
  const FieldError([this.message]);

  /// Shown under the field; null for the border alone.
  final String? message;

  @override
  bool operator ==(Object other) =>
      other is FieldError && other.message == message;

  @override
  int get hashCode => message.hashCode;
}

/// The message of a [FieldError], in rose under its field. Announced to
/// screen readers when it appears.
class FieldErrorMessage extends StatelessWidget {
  const FieldErrorMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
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

/// The place under a field for its [message]: the message fades in as the
/// form makes room for it, and out again once it is null, instead of the
/// fields below jumping by a line.
class FieldErrorSlot extends StatelessWidget {
  const FieldErrorSlot(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return SunbulaReveal(
      child: message == null ? null : FieldErrorMessage(message),
    );
  }
}
