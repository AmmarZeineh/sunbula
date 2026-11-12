import 'package:flutter/foundation.dart';

/// Reports [error], which the queue or the cache survived, with its [stack]
/// and what was being done ([context]): the app goes on, but the error is
/// not lost.
void reportSyncError(Object error, StackTrace? stack, String context) =>
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'sunbula sync',
        context: ErrorDescription(context),
      ),
    );
