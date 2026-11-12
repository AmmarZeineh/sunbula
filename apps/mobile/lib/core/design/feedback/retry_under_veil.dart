import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../../errors/failure_kind.dart';
import '../../network/api_failure.dart';
import '../../network/api_failure_message.dart';
import 'arch_veil.dart';
import 'sunbula_snackbar.dart';

/// Runs [action] (a retry or a refresh) under the arch veil with [label].
/// Should it throw, the failure snackbar says why: an [ApiFailure] (or a
/// [DioException], read as the [ApiFailure] it stands for) by its kind and
/// message, anything else as an unexpected error. Anything else is a bug,
/// so it is also reported, with its stack, through [FlutterError]. It never
/// throws.
Future<void> retryUnderVeil(
  BuildContext context,
  Future<void> Function() action,
  String label,
) async {
  try {
    await ArchVeil.run(context, Future.sync(action), label);
  } on Object catch (error, stack) {
    final failure = switch (error) {
      ApiFailure() => error,
      DioException() => ApiFailure.fromDioException(error),
      _ => null,
    };
    if (failure == null) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'sunbula feedback',
          context: ErrorDescription('while retrying under the arch veil'),
        ),
      );
    }
    if (!context.mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    if (failure != null) {
      SunbulaSnackbar.showFailure(
        context,
        kind: failureKindOf(failure),
        message: apiFailureMessage(l10n, failure),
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
