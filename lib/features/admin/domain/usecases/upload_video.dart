import 'dart:typed_data';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/admin_repository.dart';

class UploadVideo {
  final AdminRepository repository;

  UploadVideo(this.repository);

  Future<Either<Failure, void>> call({
    required String title,
    required String description,
    required String category,
    required String instructorName,
    required int durationSeconds,
    required Uint8List videoBytes,
    required String videoFileName,
    Uint8List? thumbBytes,
  }) {
    return repository.uploadVideo(
      title: title,
      description: description,
      category: category,
      instructorName: instructorName,
      durationSeconds: durationSeconds,
      videoBytes: videoBytes,
      videoFileName: videoFileName,
      thumbBytes: thumbBytes,
    );
  }
}
