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
import 'widgets/invite_code_field.dart';

/// Joining by invite (`m-auth.html`): step 1 takes the phone and the code
/// from the WhatsApp message, step 2 the password the person chooses. The
/// server checks the code only when both are sent, so an error about the
/// invite brings the person back to step 1.
///
/// A field the app refuses before going on shows why under it; a refusal by
/// the server drops the snackbar and marks the field at fault. While the
/// server answers, the arch veil covers the screen.
class RedeemInviteScreen extends StatefulWidget {
  const RedeemInviteScreen({super.key});

  @override
  State<RedeemInviteScreen> createState() => _RedeemInviteScreenState();
}

enum _Field { phone, code, password }

/// The field a refusal by the server is about, if one. The phone and code
/// are fixed on step 1, the password on step 2.
_Field? _fieldOf(AuthError error) => switch (error) {
  AuthRefused(
    code: 'INVALID_INVITE' ||
        'INVITE_CODE_MISMATCH' ||
        'INVITE_EXPIRED' ||
        'INVITE_LOCKED' ||
        'INVITE_REVOKED' ||
        'INVITE_USED',
  ) =>
    _Field.code,
  AuthRefused(code: 'INVALID_PHONE' || 'ACCOUNT_ALREADY_ACTIVE') =>
    _Field.phone,
  AuthRefused(code: 'PASSWORD_TOO_SHORT') => _Field.password,
  _ => null,
};

class _RedeemInviteScreenState extends State<RedeemInviteScreen> {
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _code = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();

  late final FieldCheck _phoneCheck = FieldCheck(
    () => Validators.compose(_phone.text, const [
      Validators.required,
      Validators.phone,
    ]),
  );
  late final FieldCheck _codeCheck = FieldCheck(
    () => Validators.inviteCode(_code.text),
  );
  late final FieldCheck _passwordCheck = FieldCheck(
    () => Validators.password(_password.text),
  );
  late final FieldCheck _confirmCheck = FieldCheck(
    () => Validators.confirmMatches(_confirm.text, _password.text),
  );

  int _step = 1;

  /// The field the server's last refusal pointed at, until it is edited.
  _Field? _refused;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _edited(_Field? field) => setState(() {
    if (field != null && _refused == field) {
      _refused = null;
    }
  });

  void _continue() {
    final phone = _phoneCheck.submit();
    final code = _codeCheck.submit();
    setState(() {
      _refused = null;
      if (phone == null && code == null) {
        _step = 2;
      }
    });
  }

  void _submit() {
    final password = _passwordCheck.submit();
    final confirm = _confirmCheck.submit();
    setState(() => _refused = null);
    if (password != null || confirm != null) {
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

  void _onRefused(BuildContext context, AuthError error) {
    final l10n = AppLocalizations.of(context);
    SunbulaSnackbar.showFailure(
      context,
      kind: authFailureKind(error),
      message: authErrorMessage(l10n, error),
    );
    final field = _fieldOf(error);
    setState(() {
      _refused = field;
      if (field == _Field.phone || field == _Field.code) {
        _step = 1;
      }
    });
  }

  FieldError? _errorOf(AppLocalizations l10n, _Field? field, FieldCheck check) {
    final failure = check.failure;
    if (failure != null) {
      return FieldError(validationMessage(l10n, failure));
    }
    return field != null && _refused == field ? const FieldError() : null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous is AuthSignedOut &&
          previous.isSubmitting(AuthForm.invite) &&
          current is AuthSignedOut &&
          current.errorFor(AuthForm.invite) != null,
      listener: (context, state) => _onRefused(
        context,
        (state as AuthSignedOut).errorFor(AuthForm.invite)!,
      ),
      builder: (context, state) {
        final submitting =
            state is AuthSignedOut && state.isSubmitting(AuthForm.invite);
        return PopScope(
          canPop: _step == 1,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && !submitting) {
              setState(() => _step = 1);
            }
          },
          child: ArchVeil(
            busy: submitting,
            label: l10n.signInBusy,
            child: _step == 1 ? _stepOne(l10n) : _stepTwo(l10n),
          ),
        );
      },
    );
  }

  Widget _stepOne(AppLocalizations l10n) {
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
            error: _errorOf(l10n, _Field.phone, _phoneCheck),
            onChanged: (_) => _edited(_Field.phone),
          ),
          const SizedBox(height: SunbulaSpace.md),
          InviteCodeField(
            label: l10n.fieldInviteCode,
            controller: _code,
            error: _errorOf(l10n, _Field.code, _codeCheck),
            onChanged: (_) => _edited(_Field.code),
          ),
          const SizedBox(height: SunbulaSpace.md),
          PrimaryButton(
            label: l10n.inviteContinue,
            expanded: true,
            tone: PrimaryButtonTone.night,
            onPressed: _continue,
          ),
        ],
      ),
    );
  }

  Widget _stepTwo(AppLocalizations l10n) {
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
              error: _errorOf(l10n, _Field.password, _passwordCheck),
              onChanged: (_) => _edited(_Field.password),
            ),
            const SizedBox(height: SunbulaSpace.md),
            SunbulaTextField(
              label: l10n.fieldPasswordConfirm,
              controller: _confirm,
              obscure: true,
              hint: l10n.fieldPasswordConfirmHint,
              textInputAction: TextInputAction.done,
              error: _errorOf(l10n, null, _confirmCheck),
              onChanged: (_) => _edited(null),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: SunbulaSpace.md),
            PrimaryButton(
              label: l10n.inviteCreateAccount,
              expanded: true,
              tone: PrimaryButtonTone.night,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
