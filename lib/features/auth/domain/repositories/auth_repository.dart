import 'package:dartz/dartz.dart';
import '../../domain/entities/user_entity.dart';
import '../../../../core/errors/failures.dart';

/// Abstract auth repository — domain layer contract.
abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signInWithEmail(
      String email, String password);
  Future<Either<Failure, UserEntity>> signUpWithEmail(
      String email, String password, String name);
  Future<Either<Failure, void>> signOut();
  Stream<UserEntity?> get currentUser;
}
