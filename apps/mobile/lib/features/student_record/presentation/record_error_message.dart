import '../../../core/errors/failure_kind.dart';
import '../../../core/network/api_failure_message.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/student_record_repository.dart';

/// The Arabic message for [error].
String recordErrorMessage(AppLocalizations l10n, RecordError error) =>
    switch (error) {
      RecordOffline() => l10n.error_NETWORK,
      RecordRefused(:final code) => errorCodeMessage(l10n, code),
      RecordUnexpected() => l10n.error_UNKNOWN,
    };

/// How [error] is shown (see [FailureKind]).
FailureKind recordFailureKind(RecordError error) => switch (error) {
  RecordOffline() => FailureKind.connection,
  RecordRefused(:final code) => failureKindOfCode(code),
  RecordUnexpected() => FailureKind.server,
};
