import '../entities/admin_user_entity.dart';
import '../repositories/admin_repository.dart';

/// Stream all users for the admin dashboard.
class GetAllUsers {
  final AdminRepository repository;

  GetAllUsers(this.repository);

  Stream<List<AdminUserEntity>> call() {
    return repository.getAllUsers();
  }
}
