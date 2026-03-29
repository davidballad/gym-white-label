import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/admin_repository.dart';

/// Activate (or change status of) a user.
class ActivateUser {
  final AdminRepository repository;

  ActivateUser(this.repository);

  Future<Either<Failure, void>> call(String uid, String status) {
    return repository.updateUserStatus(uid, status);
  }
}
