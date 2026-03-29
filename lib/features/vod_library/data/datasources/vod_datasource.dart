import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/video_model.dart';

abstract class VodDatasource {
  Stream<List<VideoModel>> streamVideos({String? category});
  Future<VideoModel> getVideoById(String id);
}

class VodDatasourceImpl implements VodDatasource {
  final FirebaseFirestore firestore;

  VodDatasourceImpl({required this.firestore});

  @override
  Stream<List<VideoModel>> streamVideos({String? category}) {
    Query query = firestore.collection('videos').orderBy('createdAt', descending: true);
    
    if (category != null && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => VideoModel.fromFirestore(doc)).toList();
    });
  }

  @override
  Future<VideoModel> getVideoById(String id) async {
    final doc = await firestore.collection('videos').doc(id).get();
    if (!doc.exists) throw Exception('Video not found');
    return VideoModel.fromFirestore(doc);
  }
}
