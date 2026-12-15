import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';

/// Base class for one use case. Every use case has one job.
abstract interface class UseCase<SuccessType, Params> {
  Future<Either<Failure, SuccessType>> call(Params params);
}

/// Use it when a use case needs no input.
class NoParams {
  const NoParams();
}
