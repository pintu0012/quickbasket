import 'dart:developer' as developer;

import 'package:analytics/src/crash_reporter.dart';

/// Development implementation: writes to the debug console / DevTools.
class ConsoleCrashReporter implements CrashReporter {
  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    developer.log(
      reason ?? 'Unhendled error',
      name: fatal ? 'CRASH' : 'ERROR',
      error: error,
      stackTrace: stackTrace,
      level: 1000, // SEVERE
    );
  }

  @override
  void log(String message) {
    developer.log(message, name: 'BREADCRUBS');
  }
}
