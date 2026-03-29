import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/admin_user_entity.dart';

/// Abstract admin repository.
abstract class AdminRepository {
  Stream<List<AdminUserEntity>> getAllUsers();
  Future<Either<Failure, void>> updateUserStatus(String uid, String status);
  Future<Either<Failure, void>> updateUserSubscription(String uid, String type);
  Future<Either<Failure, void>> uploadVideo({
    required String title,
    required String description,
    required String category,
    required String instructorName,
    required int durationSeconds,
    required Uint8List videoBytes,
    required String videoFileName,
    Uint8List? thumbBytes,
  });
}
