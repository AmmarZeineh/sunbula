import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/icons.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sunbula_text_field.dart';
import '../../../l10n/app_localizations.dart';
import 'auth_bloc.dart';
import 'auth_error_message.dart';
import 'widgets/auth_layout.dart';
import 'widgets/form_error.dart';
import 'widgets/form_heading.dart';
import 'widgets/text_link.dart';

/// Signing in with a phone number and password (`m-auth.html`).
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.onOpenInvite});

  /// Opens the invite screen, completing when the person comes back.
  final Future<void> Function() onOpenInvite;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _dismissError() =>
      context.read<AuthBloc>().add(const AuthFailureDismissed());

  void _submit() {
    if (_phone.text.trim().isEmpty || _password.text.isEmpty) {
      return;
    }
    context.read<AuthBloc>().add(
      SignInSubmitted(phone: _phone.text, password: _password.text),
    );
  }

  Future<void> _openInvite() async {
    _dismissError();
    await widget.onOpenInvite();
    if (mounted) {
      _dismissError();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthLayout(
      mark: SunbulaIcons.circle,
      brand: l10n.appTitle,
      tagline: l10n.authTagline,
      form: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final signedOut = state is AuthSignedOut ? state : null;
          final error = signedOut?.errorFor(AuthForm.signIn);
          final submitting = signedOut?.submitting != null;
          return AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FormHeading(
                  title: l10n.signInTitle,
                  subtitle: l10n.signInSubtitle,
                ),
                SunbulaTextField(
                  label: l10n.fieldPhone,
                  controller: _phone,
                  ltr: true,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  onChanged: (_) => _dismissError(),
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
                  onChanged: (_) => _dismissError(),
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: SunbulaSpace.md),
                if (error != null) FormError(authErrorMessage(l10n, error)),
                PrimaryButton(
                  label: l10n.signInAction,
                  expanded: true,
                  tone: PrimaryButtonTone.night,
                  onPressed: submitting ? null : _submit,
                ),
                const SizedBox(height: SunbulaSpace.xs),
                TextLink(label: l10n.signInHaveInvite, onTap: _openInvite),
              ],
            ),
          );
        },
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
