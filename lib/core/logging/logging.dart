import 'package:logging/logging.dart';
import 'package:flutter/foundation.dart';

final Logger appLogger = Logger('MathReference');

/// Configures the logging framework.
///
/// This should be called once at the start of the application.
void setupLogging() {
  Logger.root.level = Level.ALL; // Defaults to all, can be filtered later.

  Logger.root.onRecord.listen((record) {
    if (kDebugMode) {
      debugPrint('${record.level.name}: ${record.time}: ${record.message}');
      if (record.error != null) {
        debugPrint('Error: ${record.error}');
      }
      if (record.stackTrace != null) {
        debugPrint('Stack: ${record.stackTrace}');
      }
    }
  });
}
