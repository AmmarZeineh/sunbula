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

/// Changing the password: the current one, the new one twice. A wrong
/// current password marks its field; on success it says so and goes back
/// (the phone stays signed in with the new password).
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, required this.onSave});

  /// Changes the password; why it failed, or null.
  final Future<AuthError?> Function({
    required String current,
    required String next,
  })
  onSave;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  late final FieldCheck _currentCheck = FieldCheck(
    () => Validators.required(_current.text),
  );
  late final FieldCheck _nextCheck = FieldCheck(
    () => Validators.password(_next.text),
  );
  late final FieldCheck _confirmCheck = FieldCheck(
    () => Validators.confirmMatches(_confirm.text, _next.text),
  );

  /// The server said the current password is wrong, until it is edited.
  bool _currentRefused = false;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // A second tap before the veil's first frame: already saving.
    if (ArchVeil.isUp(context)) {
      return;
    }
    final failures = [
      _currentCheck.submit(),
      _nextCheck.submit(),
      _confirmCheck.submit(),
    ];
    setState(() => _currentRefused = false);
    if (failures.any((failure) => failure != null)) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final error = await ArchVeil.run(
      context,
      widget.onSave(current: _current.text, next: _next.text),
      l10n.accountSaving,
    );
    if (!mounted) {
      return;
    }
    if (error != null) {
      SunbulaSnackbar.showFailure(
        context,
        kind: authFailureKind(error),
        message: error == const AuthRefused('INVALID_CREDENTIALS')
            ? l10n.accountCurrentPasswordWrong
            : authErrorMessage(l10n, error),
      );
      setState(
        () =>
            _currentRefused = error == const AuthRefused('INVALID_CREDENTIALS'),
      );
      return;
    }
    SunbulaSnackbar.show(
      context,
      title: l10n.accountPasswordChanged,
      tone: SnackbarTone.success,
    );
    Navigator.of(context).pop();
  }

  FieldError? _errorOf(AppLocalizations l10n, FieldCheck check) {
    final failure = check.failure;
    return failure == null
        ? null
        : FieldError(validationMessage(l10n, failure));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final currentError =
        _errorOf(l10n, _currentCheck) ??
        (_currentRefused ? const FieldError() : null);
    return FormLayout(
      title: l10n.accountChangePassword,
      form: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SunbulaTextField(
              label: l10n.accountCurrentPassword,
              controller: _current,
              obscure: true,
              revealLabel: l10n.passwordReveal,
              concealLabel: l10n.passwordConceal,
              ltr: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.password],
              onChanged: (_) => setState(() => _currentRefused = false),
              error: currentError,
            ),
            const SizedBox(height: SunbulaSpace.md),
            SunbulaTextField(
              label: l10n.accountNewPassword,
              controller: _next,
              obscure: true,
              revealLabel: l10n.passwordReveal,
              concealLabel: l10n.passwordConceal,
              ltr: true,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => setState(() {}),
              error: _errorOf(l10n, _nextCheck),
            ),
            const SizedBox(height: SunbulaSpace.md),
            SunbulaTextField(
              label: l10n.fieldPasswordConfirm,
              controller: _confirm,
              obscure: true,
              revealLabel: l10n.passwordReveal,
              concealLabel: l10n.passwordConceal,
              ltr: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _save(),
              error: _errorOf(l10n, _confirmCheck),
            ),
            const SizedBox(height: SunbulaSpace.lg),
            PrimaryButton(label: l10n.accountSave, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
