import 'package:dartz/dartz.dart';
import 'failure.dart';

/// Base use case interface.
abstract class UseCase<Output, Params> {
  Future<Either<Failure, Output>> call(Params params);
}

/// Use case with no parameters.
abstract class NoParamsUseCase<Output> {
  Future<Either<Failure, Output>> call();
}
