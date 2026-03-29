import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/video_entity.dart';

abstract class VodRepository {
  Stream<List<VideoEntity>> streamVideos({String? category});
  Future<Either<Failure, VideoEntity>> getVideoById(String id);
}
