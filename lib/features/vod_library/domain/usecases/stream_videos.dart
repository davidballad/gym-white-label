import '../entities/video_entity.dart';
import '../repositories/vod_repository.dart';

class StreamVideos {
  final VodRepository repository;

  StreamVideos(this.repository);

  Stream<List<VideoEntity>> call({String? category}) {
    return repository.streamVideos(category: category);
  }
}
