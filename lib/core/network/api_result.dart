import '../error/failures.dart';

/// Success / failure wrapper returned by every API call (DioClient).
sealed class ApiResult<T> {
  const ApiResult();

  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) =>
      switch (this) {
        ApiSuccess<T>(:final data) => success(data),
        ApiFailure<T>(failure: final f) => failure(f),
      };

  bool get isSuccess => this is ApiSuccess<T>;
}

class ApiSuccess<T> extends ApiResult<T> {
  const ApiSuccess(this.data);
  final T data;
}

class ApiFailure<T> extends ApiResult<T> {
  const ApiFailure(this.failure);
  final Failure failure;
}
