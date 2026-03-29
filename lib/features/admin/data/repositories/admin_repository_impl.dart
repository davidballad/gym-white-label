import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/admin_user_entity.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_datasource.dart';

/// Concrete implementation of [AdminRepository].
class AdminRepositoryImpl implements AdminRepository {
  final AdminDatasource datasource;

  AdminRepositoryImpl({required this.datasource});

  @override
  Stream<List<AdminUserEntity>> getAllUsers() {
    return datasource.getAllUsers();
  }

  @override
  Future<Either<Failure, void>> updateUserStatus(
      String uid, String status) async {
    try {
      await datasource.updateUserStatus(uid, status);
      return const Right(null);
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateUserSubscription(
      String uid, String type) async {
    try {
      await datasource.updateUserSubscription(uid, type);
      return const Right(null);
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> uploadVideo({
    required String title,
    required String description,
    required String category,
    required String instructorName,
    required int durationSeconds,
    required Uint8List videoBytes,
    required String videoFileName,
    Uint8List? thumbBytes,
  }) async {
    try {
      await datasource.uploadVideo(
        title: title,
        description: description,
        category: category,
        instructorName: instructorName,
        durationSeconds: durationSeconds,
        videoBytes: videoBytes,
        videoFileName: videoFileName,
        thumbBytes: thumbBytes,
      );
      return const Right(null);
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }
}
