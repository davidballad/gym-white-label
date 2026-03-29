import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/admin_repository.dart';

/// Update a user's subscription type.
class UpdateSubscription {
  final AdminRepository repository;

  UpdateSubscription(this.repository);

  Future<Either<Failure, void>> call(String uid, String type) {
    return repository.updateUserSubscription(uid, type);
  }
}
