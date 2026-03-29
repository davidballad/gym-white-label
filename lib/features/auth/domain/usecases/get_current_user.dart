import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

/// Stream the current authenticated user.
class GetCurrentUser {
  final AuthRepository repository;

  GetCurrentUser(this.repository);

  Stream<UserEntity?> call() {
    return repository.currentUser;
  }
}
