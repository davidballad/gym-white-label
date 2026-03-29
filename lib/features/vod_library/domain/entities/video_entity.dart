import 'package:equatable/equatable.dart';

class VideoEntity extends Equatable {
  final String id;
  final String title;
  final String description;
  final String category;
  final String thumbnailUrl;
  final String videoUrl;
  final int durationSeconds;
  final String instructorName;
  final DateTime createdAt;

  const VideoEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.durationSeconds,
    required this.instructorName,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        category,
        thumbnailUrl,
        videoUrl,
        durationSeconds,
        instructorName,
        createdAt,
      ];
}
