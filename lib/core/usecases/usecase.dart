import 'package:dartz/dartz.dart';
import '../errors/failures.dart';

/// Contract for all use cases in the app.
/// [Type] is the return type, [Params] is the input.
abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

/// For use cases that take no parameters.
class NoParams {
  const NoParams();
}
