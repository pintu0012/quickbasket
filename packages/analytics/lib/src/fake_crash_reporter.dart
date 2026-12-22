import 'package:analytics/src/crash_reporter.dart';

typedef RecordError = ({
  Object error,
  StackTrace? stackTrace,
  String? reason,
  bool fatal,
});

//Test double that remembers everything reported to it.
class FakeCrashReporter implements CrashReporter {
  final List<RecordError> errors = [];
  final List<String> breadcrumbs = [];
  @override
  void log(String message) {
    return breadcrumbs.add(message);
  }

  @override
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    errors.add((
      error: error,
      stackTrace: stackTrace,
      reason: reason,
      fatal: fatal,
    ));
  }
}
