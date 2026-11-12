import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_bloc.dart';

/// Drops the failure snackbar each time a sign-out is refused because
/// records are unsent, with the approved words "بعد إرسال السجلات".
class SignOutRefusedListener extends StatelessWidget {
  const SignOutRefusedListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous is AuthSignedIn &&
          current is AuthSignedIn &&
          current.signOutRefusals > previous.signOutRefusals,
      listener: (context, state) => SunbulaSnackbar.show(
        context,
        title: AppLocalizations.of(context).accountSignOutBlocked,
      ),
      child: child,
    );
  }
}
