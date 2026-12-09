import 'package:papo/core/app_failure.dart';

/// Outcome of any Service or Repository call («Result بدل exceptions»).
///
/// Layers never throw across boundaries; they return [Ok] or [Err] and the
/// caller reads it with an exhaustive `switch` («sealed classes»).
sealed class Result<T> {
  const new();

  /// Wraps [body] so that any thrown error becomes an [Err] with [onError].
  static Future<Result<T>> guard<T>(
    Future<T> Function() body, {
    required AppFailure Function(Object error) onError,
  }) async {
    try {
      return Ok(await body());
    } on Object catch (error) {
      return Err(onError(error));
    }
  }
}

final class Ok<T> extends Result<T> {
  const new(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const new(this.failure);
  final AppFailure failure;
}
