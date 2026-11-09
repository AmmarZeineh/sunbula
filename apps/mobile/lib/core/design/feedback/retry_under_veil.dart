import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../../errors/failure_kind.dart';
import '../../network/api_failure.dart';
import '../../network/api_failure_message.dart';
import 'arch_veil.dart';
import 'sunbula_snackbar.dart';

/// Runs [action] (a retry or a refresh) under the arch veil with [label].
/// Should it throw, the failure snackbar says why: an [ApiFailure] by its
/// kind and message, anything else as an unexpected error. It never throws.
Future<void> retryUnderVeil(
  BuildContext context,
  Future<void> Function() action,
  String label,
) async {
  try {
    await ArchVeil.run(context, Future.sync(action), label);
  } on Object catch (error) {
    if (!context.mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    if (error is ApiFailure) {
      SunbulaSnackbar.showFailure(
        context,
        kind: failureKindOf(error),
        message: apiFailureMessage(l10n, error),
      );
    } else {
      SunbulaSnackbar.showFailure(
        context,
        kind: FailureKind.server,
        message: l10n.error_UNKNOWN,
      );
    }
  }
}
