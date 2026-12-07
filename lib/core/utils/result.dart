import '../error/failures.dart';

abstract class Result<T> {
  const Result();

  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  });

  bool get isSuccess;
  bool get isFailure;
}

class Success<T> extends Result<T> {
  final T data;

  const Success(this.data);

  @override
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) {
    return success(data);
  }

  @override
  bool get isSuccess => true;

  @override
  bool get isFailure => false;
}

class FailureResult<T> extends Result<T> {
  final Failure failure;

  const FailureResult(this.failure);

  @override
  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) {
    return failure(this.failure);
  }

  @override
  bool get isSuccess => false;

  @override
  bool get isFailure => true;
}
