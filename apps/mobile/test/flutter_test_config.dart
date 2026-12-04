import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Allows minor cross-OS Skia anti-aliasing / subpixel rasterization differences
/// (~0.64%–2.25% observed between Windows and Ubuntu CI runners on grain &
/// icon edges) while still failing on genuine layout or palette regressions.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (goldenFileComparator is LocalFileComparator) {
    final baseDir = (goldenFileComparator as LocalFileComparator).basedir;
    goldenFileComparator = _CrossOsGoldenFileComparator(
      baseDir.resolve('flutter_test_config.dart'),
      precisionTolerance: 0.03,
    );
  }
  await testMain();
}

class _CrossOsGoldenFileComparator extends LocalFileComparator {
  _CrossOsGoldenFileComparator(
    super.testFile, {
    required this.precisionTolerance,
  });

  final double precisionTolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (!result.passed && result.diffPercent <= precisionTolerance) {
      debugPrint(
        'Golden "$golden" within cross-OS tolerance '
        '(${(result.diffPercent * 100).toStringAsFixed(2)}% <= '
        '${(precisionTolerance * 100).toStringAsFixed(1)}%).',
      );
      return true;
    }
    if (!result.passed) {
      final error = await generateFailureOutput(result, golden, basedir);
      throw FlutterError(error);
    }
    return result.passed;
  }
}
