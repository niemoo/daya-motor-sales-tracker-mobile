import 'package:fpdart/fpdart.dart';
import 'package:mobile/core/errors/api_failure.dart';

typedef ApiResult<T> = Either<ApiFailure, T>;
typedef ResultFuture<T> = Future<ApiResult<T>>;
typedef ResultVoid = ResultFuture<Unit>;
