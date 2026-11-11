import '../../l10n/app_localizations.dart';
import 'validation_failure.dart';

/// The form adapter of [ValidationFailure]: its Arabic message, shown under
/// the field at fault. Where the server has the same rule, the same words as
/// its `error_<CODE>`.
String validationMessage(AppLocalizations l10n, ValidationFailure failure) =>
    switch (failure) {
      ValidationFailure.required => l10n.validationRequired,
      ValidationFailure.invalidPhone => l10n.error_INVALID_PHONE,
      ValidationFailure.passwordTooShort => l10n.error_PASSWORD_TOO_SHORT,
      ValidationFailure.passwordTooLong => l10n.validationPasswordTooLong,
      ValidationFailure.confirmMismatch => l10n.invitePasswordMismatch,
      ValidationFailure.invalidInviteCode => l10n.error_INVALID_INVITE,
      ValidationFailure.invalidTransferCode => l10n.error_INVALID_TRANSFER_CODE,
      ValidationFailure.invalidPersonName => l10n.error_INVALID_NAME,
      ValidationFailure.invalidStudentName => l10n.error_INVALID_STUDENT_NAME,
      ValidationFailure.invalidCircleName => l10n.error_INVALID_CIRCLE_NAME,
      ValidationFailure.noScheduleDays => l10n.error_INVALID_SCHEDULE_DAYS,
      ValidationFailure.repeatedPhone => l10n.validationRepeatedPhone,
    };
