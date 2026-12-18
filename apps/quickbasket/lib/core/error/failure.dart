/// A typed, expected failure returned across layers instead of throwing.
///
/// [message] is developer-facing. User-facing text is chosen in the
/// presentation layer (and localized in Sprint 8).
sealed class Failure {
  const new(this.message);

  final String message;
}

/// No connection, DNS failure, or request timeout.
final class NetworkFailure extends Failure {
  const new([super.message = 'No internet connection']);
}

/// The server responded with an error status (5xx or an unexpected 4xx).
final class ServerFailure extends Failure {
  const new({this.statusCode, String message = 'Server error'})
    : super(message);
  final int? statusCode;
}

/// 401 that could not be recovered (e.g., refresh token expired).
final class UnauthorizedFailure extends Failure {
  const new([super.message = 'Session expired']);
}

/// Input rejected by client or server validation.
final class ValidationFailure extends Failure {
  const new(super.message, {this.fieldErrors = const {}});

  /// Field name -> error message, e.g. {'phone': 'Invalid number'}.
  final Map<String, String> fieldErrors;
}

/// Local storage read/write failed or data was missing/corrupt.
final class CacheFailure extends Failure {
  const new([super.message = 'Local data unavailable']);
}

/// Anything not mapped above. Always reported to the crash reporter.
final class UnexpectedFailure extends Failure {
  const new(this.error, [this.stackTrace]) : super('Unexpected error');

  final Object error;
  final StackTrace? stackTrace;
}
