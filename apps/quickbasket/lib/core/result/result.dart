import 'package:quickbasket/core/error/failure.dart';

/// The outcome of an operation that can fail in an expected way.
///
/// Prefer `switch` with pattern matching; the compiler enforces that both
/// cases are handled.
sealed class Result<T> {
  const new();

  bool get isOk => this is Ok<T>;

  /// The value if [Ok], otherwise `null`.
  T? get valueOrNull => switch (this) {
    Ok(:final value) => value,
    Err() => null,
  };

  /// Transforms the value of an [Ok]; passes an [Err] through unchanged.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Ok(:final value) => Ok(transform(value)),
    Err(:final failure) => Err(failure),
  };

  /// Collapses both cases into a single value.
  R fold<R>({
    required R Function(T value) onOk,
    required R Function(Failure failure) onErr,
  }) => switch (this) {
    Ok(:final value) => onOk(value),
    Err(:final failure) => onErr(failure),
  };
}

final class Ok<T> extends Result<T> {
  const new(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const new(this.failure);

  final Failure failure;
}
