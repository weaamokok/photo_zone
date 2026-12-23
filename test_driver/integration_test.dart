import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Runs the integration tests and saves their screenshots to
/// build/screenshots.
///
///     flutter drive --driver=test_driver/integration_test.dart \
///       --target=integration_test/flows_test.dart -d <device>
Future<void> main() => integrationDriver(
      onScreenshot: (name, bytes, [args]) async {
        final file = File('build/screenshots/$name.png');
        await file.create(recursive: true);
        await file.writeAsBytes(bytes);
        return true;
      },
    );
