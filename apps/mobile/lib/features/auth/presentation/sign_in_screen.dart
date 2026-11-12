import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/field_error.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sunbula_text_field.dart';
import '../../../core/validation/field_check.dart';
import '../../../core/validation/validation_message.dart';
import '../../../core/validation/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_error.dart';
import 'auth_bloc.dart';
import 'auth_error_message.dart';
import 'widgets/auth_layout.dart';
import 'widgets/form_heading.dart';
import 'widgets/text_link.dart';

/// Signing in with a phone number and password (`m-auth.html`).
///
/// A field the app refuses before sending shows why under it; a refusal by
/// the server drops the snackbar and marks the field at fault. While the
/// server answers, the arch veil covers the screen.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.onOpenInvite});

  /// Opens the invite screen, completing when the person comes back.
  final Future<void> Function() onOpenInvite;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

enum _Field { phone, password }

/// The field a refusal by the server is about, if one.
_Field? _fieldOf(AuthError error) => switch (error) {
  AuthRefused(code: 'INVALID_CREDENTIALS') => _Field.password,
  AuthRefused(code: 'INVALID_PHONE' || 'ACCOUNT_NOT_FOUND') => _Field.phone,
  _ => null,
};

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();

  late final FieldCheck _phoneCheck = FieldCheck(
    () => Validators.compose(_phone.text, const [
      Validators.required,
      Validators.phone,
    ]),
  );
  late final FieldCheck _passwordCheck = FieldCheck(
    () => Validators.required(_password.text),
  );

  /// The field the server's last refusal pointed at, until it is edited.
  _Field? _refused;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _edited(_Field field) => setState(() {
    if (_refused == field) {
      _refused = null;
    }
  });

  void _submit() {
    final phone = _phoneCheck.submit();
    final password = _passwordCheck.submit();
    setState(() => _refused = null);
    if (phone != null || password != null) {
      return;
    }
    context.read<AuthBloc>().add(
      SignInSubmitted(phone: _phone.text, password: _password.text),
    );
  }

  Future<void> _openInvite() async {
    context.read<AuthBloc>().add(const AuthFailureDismissed());
    await widget.onOpenInvite();
  }

  void _onRefused(BuildContext context, AuthError error) {
    final l10n = AppLocalizations.of(context);
    SunbulaSnackbar.showFailure(
      context,
      kind: authFailureKind(error),
      message: authErrorMessage(l10n, error),
    );
    setState(() => _refused = _fieldOf(error));
  }

  FieldError? _errorOf(AppLocalizations l10n, _Field field, FieldCheck check) {
    final failure = check.failure;
    if (failure != null) {
      return FieldError(validationMessage(l10n, failure));
    }
    return _refused == field ? const FieldError() : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous is AuthSignedOut &&
          previous.isSubmitting(AuthForm.signIn) &&
          current is AuthSignedOut &&
          current.errorFor(AuthForm.signIn) != null,
      listener: (context, state) => _onRefused(
        context,
        (state as AuthSignedOut).errorFor(AuthForm.signIn)!,
      ),
      builder: (context, state) {
        final submitting =
            state is AuthSignedOut && state.isSubmitting(AuthForm.signIn);
        return ArchVeil(
          busy: submitting,
          label: l10n.signInBusy,
          child: _layout(l10n),
        );
      },
    );
  }

  Widget _layout(AppLocalizations l10n) {
    return AuthLayout(
      mark: SunbulaIcons.circle,
      brand: l10n.appTitle,
      tagline: l10n.authTagline,
      form: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormHeading(title: l10n.signInTitle, subtitle: l10n.signInSubtitle),
            SunbulaTextField(
              label: l10n.fieldPhone,
              controller: _phone,
              ltr: true,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              error: _errorOf(l10n, _Field.phone, _phoneCheck),
              onChanged: (_) => _edited(_Field.phone),
            ),
            const SizedBox(height: SunbulaSpace.md),
            SunbulaTextField(
              label: l10n.fieldPassword,
              controller: _password,
              obscure: true,
              revealLabel: l10n.passwordReveal,
              concealLabel: l10n.passwordConceal,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              error: _errorOf(l10n, _Field.password, _passwordCheck),
              onChanged: (_) => _edited(_Field.password),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: SunbulaSpace.md),
            PrimaryButton(
              label: l10n.signInAction,
              expanded: true,
              tone: PrimaryButtonTone.night,
              onPressed: _submit,
            ),
            const SizedBox(height: SunbulaSpace.xs),
            TextLink(label: l10n.signInHaveInvite, onTap: _openInvite),
          ],
        ),
      ),
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(26, SunbulaSpace.lg, 26, 0),
        child: Text(
          l10n.signInForgotPassword,
          style: SunbulaType.caption.copyWith(
            color: SunbulaColors.mute,
            height: 1.8,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
