import 'package:dio/dio.dart';
import 'package:quickbasket/core/error/failure.dart';

/// Converts Dio's exceptions into the app's typed [Failure]s.
/// This is the only place in the app that knows about DioException types.
extension DioExceptionMapper on DioException {
  Failure toFailure() => switch (type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout ||
    DioExceptionType.connectionError => const NetworkFailure(),
    DioExceptionType.badCertificate => const NetworkFailure(
      'Untrusted certificate',
    ),
    DioExceptionType.badResponse => _failureFromResponse(response),
    // Cancellation arrives with search (Sprint 3), which adds a
    // CancelledFailure. Until then a cancel is unexpected.
    DioExceptionType.cancel => UnexpectedFailure(this, stackTrace),
    DioExceptionType.unknown => switch (error) {
      FormatException() => const ServerFailure(message: 'Malformed response'),
      _ => UnexpectedFailure(error ?? this, stackTrace),
    },
  };
}

Failure _failureFromResponse(Response<dynamic>? response) {
  final status = response?.statusCode;

  // Most APIs (including DummyJSON) send {"message": "..."} on errors.
  final message = switch (response?.data) {
    {'message': final String m} => m,
    _ => null,
  };

  return switch (status) {
    401 => UnauthorizedFailure(message ?? 'Session expired'),
    400 || 422 => ValidationFailure(message ?? 'Invalid request'),
    _ => ServerFailure(statusCode: status, message: message ?? 'Server error'),
  };
}
