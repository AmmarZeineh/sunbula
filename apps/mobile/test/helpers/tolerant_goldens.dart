import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Compares goldens like the default comparator but accepts a difference of
/// up to [tolerance] (a fraction of the pixels). Only for goldens whose
/// blur or shadow rasterizes a few pixels differently on x86_64 (CI) and
/// arm64 (the local Docker check); everything else stays pixel-exact.
final class TolerantGoldenComparator extends LocalFileComparator {
  TolerantGoldenComparator(super.testFile, {required this.tolerance});

  final double tolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= tolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}

/// Uses a [TolerantGoldenComparator] for the goldens of [testFile] (its
/// path relative to the package, e.g. `test/core/x_test.dart`) and restores
/// the default comparator afterwards.
void useTolerantGoldens(String testFile, {double tolerance = 0.001}) {
  late GoldenFileComparator previous;
  setUpAll(() {
    previous = goldenFileComparator;
    goldenFileComparator = TolerantGoldenComparator(
      Uri.file('${Uri.base.toFilePath()}$testFile'),
      tolerance: tolerance,
    );
  });
  tearDownAll(() => goldenFileComparator = previous);
}
