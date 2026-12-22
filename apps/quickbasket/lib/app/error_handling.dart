import 'dart:async';

import 'package:analytics/analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Routes every uncaught error to [reporter]. Call once, before runApp.
void installErrorHandlers(CrashReporter reporter) {
  // 1. Errors inside the Flutter framework: build, layout, paint, gestures.
  FlutterError.onError = (details) {
    FlutterError.presentError(details); // keep normal console output
    unawaited(
      reporter.recordError(
        details.exception,
        details.stack,
        reason: details.context?.toDescription(),
      ),
    );
  };

  // 2. Uncaught async errors: a Future nobody awaited, a stream without onError
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(reporter.recordError(error, stack, fatal: true));
    return true; // handled: don't let the engine treat it as fatal
  };

  // 3. What a widget shows when its build() throws.
  ErrorWidget.builder = (details) => AppErrorWidget(details: details);
}

/// Replaces the red error screen. Shows details only in debug builds.
class AppErrorWidget extends StatelessWidget {
  const new({required this.details, super.key});

  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    final message = kReleaseMode
        ? 'Something went wrong. Please try again.'
        : details.exceptionAsString();

    // No Material/Theme here on purpose: the error may have happened above
    // them, so this widget must render with nothing but Directionality.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFF3E0),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFB71C1C),
                fontSize: 14,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
