/// Reports errors and breadcrubms to a crash backend (console, Sentry, etc).
abstract interface class CrashReporter {
  /// Reports an error. [fatal] marks erorrs that nothing else caught.
  Future<void> recordError(
    Object error,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  });

  /// Adds a breadcrumb: a short trail of what happened before an error.
  void log(String message);
}
