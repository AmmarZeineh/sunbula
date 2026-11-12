import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/student_record_repository.dart';
import 'record_error_message.dart';
import 'student_record_bloc.dart';

/// Loads the record of the [StudentRecordBloc] above [context] again, and
/// when that fails drops the failure snackbar saying why (the record stays).
/// Never throws.
Future<void> refreshRecord(BuildContext context) async {
  final done = Completer<RecordError?>();
  context.read<StudentRecordBloc>().add(StudentRecordRefreshed(done: done));
  final error = await done.future;
  if (error != null && context.mounted) {
    showRecordFailure(context, error);
  }
}

/// Drops the failure snackbar for [error].
void showRecordFailure(BuildContext context, RecordError error) {
  SunbulaSnackbar.showFailure(
    context,
    kind: recordFailureKind(error),
    message: recordErrorMessage(AppLocalizations.of(context), error),
  );
}
