import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Collects what the code under test reports through
/// [FlutterError.reportError] instead of printing it, until the test ends.
List<FlutterErrorDetails> captureReportedErrors() {
  final reported = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = reported.add;
  addTearDown(() => FlutterError.onError = previous);
  return reported;
}
