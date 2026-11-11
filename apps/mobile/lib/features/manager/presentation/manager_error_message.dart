import '../../../core/errors/failure_kind.dart';
import '../../../core/network/api_failure_message.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/manager_repository.dart';

/// The Arabic message for [error].
String managerErrorMessage(AppLocalizations l10n, Object error) =>
    switch (error) {
      ManagerOffline() => l10n.error_NETWORK,
      ManagerRefused(:final code) => errorCodeMessage(l10n, code),
      _ => l10n.error_UNKNOWN,
    };

/// How [error] is shown (see [FailureKind]).
FailureKind managerFailureKind(Object error) => switch (error) {
  ManagerOffline() => FailureKind.connection,
  ManagerRefused(:final code) => failureKindOfCode(code),
  _ => FailureKind.server,
};
