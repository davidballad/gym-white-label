import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/video_entity.dart';
import '../repositories/vod_repository.dart';

class GetVideoById {
  final VodRepository repository;

  GetVideoById(this.repository);

  Future<Either<Failure, VideoEntity>> call(String id) async {
    return await repository.getVideoById(id);
  }
}
