import 'package:flutter/material.dart';

import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/field_error.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/form_layout.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sunbula_text_field.dart';
import '../../../core/validation/field_check.dart';
import '../../../core/validation/validation_message.dart';
import '../../../core/validation/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/auth_error.dart';
import '../../auth/presentation/auth_error_message.dart';

/// The account's name: one field, saved on the server. On success it
/// says so and goes back; a failure drops the snackbar and keeps what was
/// typed.
class EditNameScreen extends StatefulWidget {
  const EditNameScreen({super.key, required this.name, required this.onSave});

  /// The name now; null when the account has none.
  final String? name;

  /// Saves the name; why it failed, or null.
  final Future<AuthError?> Function(String fullName) onSave;

  @override
  State<EditNameScreen> createState() => _EditNameScreenState();
}

class _EditNameScreenState extends State<EditNameScreen> {
  late final TextEditingController _name = TextEditingController(
    text: widget.name ?? '',
  );
  late final FieldCheck _check = FieldCheck(
    () => Validators.personName(_name.text),
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // A second tap before the veil's first frame: already saving.
    if (ArchVeil.isUp(context)) {
      return;
    }
    final failure = _check.submit();
    setState(() {});
    if (failure != null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final error = await ArchVeil.run(
      context,
      widget.onSave(_name.text.trim()),
      l10n.accountSaving,
    );
    if (!mounted) {
      return;
    }
    if (error != null) {
      SunbulaSnackbar.showFailure(
        context,
        kind: authFailureKind(error),
        message: authErrorMessage(l10n, error),
      );
      return;
    }
    SunbulaSnackbar.show(
      context,
      title: l10n.accountNameSaved,
      tone: SnackbarTone.success,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = _check.failure;
    return FormLayout(
      title: l10n.accountName,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SunbulaTextField(
            label: l10n.accountName,
            controller: _name,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.name],
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
            error: failure == null
                ? null
                : FieldError(validationMessage(l10n, failure)),
          ),
          const SizedBox(height: SunbulaSpace.lg),
          PrimaryButton(label: l10n.accountSave, onPressed: _save),
        ],
      ),
    );
  }
}
