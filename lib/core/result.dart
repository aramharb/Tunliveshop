/// Outcome of an operation that can fail, passed across layers instead of
/// throwing into widgets.
sealed class Result<T> {
  const Result();
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final AppFailure failure;
}

/// Typed failures. Add cases here; switches over them stay exhaustive.
sealed class AppFailure {
  const AppFailure();
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure();
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure();
}

final class StreamFailure extends AppFailure {
  const StreamFailure(this.reason);
  final String reason;
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure(this.error);
  final Object error;
}
