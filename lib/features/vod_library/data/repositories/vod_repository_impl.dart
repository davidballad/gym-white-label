import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/video_entity.dart';
import '../../domain/repositories/vod_repository.dart';
import '../datasources/vod_datasource.dart';

class VodRepositoryImpl implements VodRepository {
  final VodDatasource datasource;

  VodRepositoryImpl({required this.datasource});

  @override
  Stream<List<VideoEntity>> streamVideos({String? category}) {
    return datasource.streamVideos(category: category);
  }

  @override
  Future<Either<Failure, VideoEntity>> getVideoById(String id) async {
    try {
      final video = await datasource.getVideoById(id);
      return Right(video);
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }
}
