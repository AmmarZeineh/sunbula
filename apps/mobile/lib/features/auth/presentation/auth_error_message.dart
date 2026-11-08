import '../../../core/network/api_failure_message.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/auth_error.dart';

/// The Arabic message for [error].
String authErrorMessage(AppLocalizations l10n, AuthError error) =>
    switch (error) {
      AuthOffline() => l10n.error_NETWORK,
      AuthRefused(:final code) => errorCodeMessage(l10n, code),
      AuthUnexpected() => l10n.error_UNKNOWN,
      AuthNoRole() => l10n.authNoRole,
    };
