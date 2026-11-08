import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/icons.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sunbula_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_error.dart';
import 'auth_bloc.dart';
import 'auth_error_message.dart';
import 'widgets/auth_layout.dart';
import 'widgets/form_error.dart';
import 'widgets/form_heading.dart';
import 'widgets/invite_code_field.dart';

/// Joining by invite (`m-auth.html`): step 1 takes the phone and the code
/// from the WhatsApp message, step 2 the password the person chooses. The
/// server checks the code only when both are sent, so an error about the
/// invite brings the person back to step 1.
class RedeemInviteScreen extends StatefulWidget {
  const RedeemInviteScreen({super.key});

  /// The shortest password the server accepts.
  static const int minPasswordLength = 8;

  @override
  State<RedeemInviteScreen> createState() => _RedeemInviteScreenState();
}

/// Errors about the phone or the invite itself: fixed on step 1.
const Set<String> _inviteCodes = {
  'INVALID_INVITE',
  'INVITE_CODE_MISMATCH',
  'INVITE_EXPIRED',
  'INVITE_LOCKED',
  'INVITE_REVOKED',
  'INVITE_USED',
  'INVALID_PHONE',
  'ACCOUNT_ALREADY_ACTIVE',
};

bool _isAboutInvite(AuthError error) =>
    error is AuthRefused && _inviteCodes.contains(error.code);

class _RedeemInviteScreenState extends State<RedeemInviteScreen> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  int _step = 1;

  /// A problem the app found itself, before sending (step 2).
  String? _localError;

  @override
  void initState() {
    super.initState();
    _phone.addListener(_redraw);
    _code.addListener(_redraw);
  }

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _redraw() => setState(() {});

  void _dismissError() {
    if (_localError != null) {
      setState(() => _localError = null);
    }
    context.read<AuthBloc>().add(const AuthFailureDismissed());
  }

  bool get _stepOneComplete =>
      _phone.text.trim().isNotEmpty &&
      _code.text.length == InviteCodeField.length;

  void _continue() {
    _dismissError();
    setState(() => _step = 2);
  }

  void _submit(AppLocalizations l10n) {
    final String? problem;
    if (_password.text.length < RedeemInviteScreen.minPasswordLength) {
      problem = l10n.error_PASSWORD_TOO_SHORT;
    } else if (_confirm.text != _password.text) {
      problem = l10n.invitePasswordMismatch;
    } else {
      problem = null;
    }
    if (problem != null) {
      setState(() => _localError = problem);
      return;
    }
    context.read<AuthBloc>().add(
      InviteSubmitted(
        phone: _phone.text,
        code: _code.text,
        password: _password.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current is AuthSignedOut &&
          current.errorFor(AuthForm.invite) != null &&
          (previous is! AuthSignedOut ||
              previous.errorFor(AuthForm.invite) == null),
      listener: (context, state) {
        final error = (state as AuthSignedOut).errorFor(AuthForm.invite);
        if (error != null && _isAboutInvite(error)) {
          setState(() => _step = 1);
        }
      },
      child: PopScope(
        canPop: _step == 1,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _dismissError();
            setState(() => _step = 1);
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            final signedOut = state is AuthSignedOut ? state : null;
            final serverError = signedOut?.errorFor(AuthForm.invite);
            final submitting =
                signedOut?.isSubmitting(AuthForm.invite) ?? false;
            final serverMessage = serverError == null
                ? null
                : authErrorMessage(l10n, serverError);
            return _step == 1
                ? _stepOne(l10n, serverMessage)
                : _stepTwo(l10n, _localError ?? serverMessage, submitting);
          },
        ),
      ),
    );
  }

  Widget _stepOne(AppLocalizations l10n, String? error) {
    return AuthLayout(
      mark: SunbulaIcons.invite,
      brand: l10n.inviteWelcome,
      tagline: l10n.inviteWelcomeTagline,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormHeading(
            title: l10n.inviteCodeTitle,
            subtitle: l10n.inviteCodeSubtitle,
            step: 1,
            steps: 2,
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
          InviteCodeField(
            label: l10n.fieldInviteCode,
            controller: _code,
            onChanged: (_) => _dismissError(),
          ),
          const SizedBox(height: SunbulaSpace.md),
          if (error != null) FormError(error),
          PrimaryButton(
            label: l10n.inviteContinue,
            expanded: true,
            tone: PrimaryButtonTone.night,
            onPressed: _stepOneComplete ? _continue : null,
          ),
        ],
      ),
    );
  }

  Widget _stepTwo(AppLocalizations l10n, String? error, bool submitting) {
    return AuthLayout(
      mark: SunbulaIcons.password,
      brand: l10n.invitePasswordHeader,
      tagline: l10n.invitePasswordTagline,
      form: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormHeading(
              title: l10n.invitePasswordTitle,
              subtitle: l10n.invitePasswordSubtitle,
              step: 2,
              steps: 2,
            ),
            SunbulaTextField(
              label: l10n.fieldPassword,
              controller: _password,
              obscure: true,
              revealLabel: l10n.passwordReveal,
              concealLabel: l10n.passwordConceal,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => _dismissError(),
            ),
            const SizedBox(height: SunbulaSpace.md),
            SunbulaTextField(
              label: l10n.fieldPasswordConfirm,
              controller: _confirm,
              obscure: true,
              hint: l10n.fieldPasswordConfirmHint,
              textInputAction: TextInputAction.done,
              onChanged: (_) => _dismissError(),
              onSubmitted: (_) => _submit(l10n),
            ),
            const SizedBox(height: SunbulaSpace.md),
            if (error != null) FormError(error),
            PrimaryButton(
              label: l10n.inviteCreateAccount,
              expanded: true,
              tone: PrimaryButtonTone.night,
              onPressed: submitting ? null : () => _submit(l10n),
            ),
          ],
        ),
      ),
    );
  }
}
