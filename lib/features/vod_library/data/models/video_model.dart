import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/video_entity.dart';

class VideoModel extends VideoEntity {
  const VideoModel({
    required super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.thumbnailUrl,
    required super.videoUrl,
    required super.durationSeconds,
    required super.instructorName,
    required super.createdAt,
  });

  factory VideoModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VideoModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? 'General',
      thumbnailUrl: data['thumbnailUrl'] ?? data['thumbnail_url'] ?? '',
      videoUrl: data['videoUrl'] ?? data['video_url'] ?? '',
      durationSeconds: (data['durationSeconds'] ?? data['duration_seconds'] ?? 0) as int,
      instructorName: data['instructorName'] ?? data['instructor_name'] ?? 'Unknown',
      createdAt: (data['createdAt'] != null)
          ? (data['createdAt'] as Timestamp).toDate()
          : (data['created_at'] != null)
              ? (data['created_at'] as Timestamp).toDate()
              : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'thumbnailUrl': thumbnailUrl,
      'videoUrl': videoUrl,
      'durationSeconds': durationSeconds,
      'instructorName': instructorName,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
