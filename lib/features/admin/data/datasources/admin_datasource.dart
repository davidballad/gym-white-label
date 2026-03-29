import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../domain/entities/admin_user_entity.dart';

/// Contract for admin data operations.
abstract class AdminDatasource {
  Stream<List<AdminUserEntity>> getAllUsers();
  Future<void> updateUserStatus(String uid, String status);
  Future<void> updateUserSubscription(String uid, String type);
  Future<void> uploadVideo({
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

/// Firestore implementation.
class AdminDatasourceImpl implements AdminDatasource {
  final FirebaseFirestore firestore;

  AdminDatasourceImpl({required this.firestore});

  @override
  Stream<List<AdminUserEntity>> getAllUsers() {
    return firestore
        .collection('users')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              return AdminUserEntity(
                uid: doc.id,
                email: data['email'] ?? '',
                displayName: data['displayName'],
                role: data['role'] ?? 'member',
                membershipStatus: data['membership_status'] ?? 'pending',
                subscriptionType: data['subscription_type'] ?? 'none',
              );
            }).toList());
  }

  @override
  Future<void> updateUserStatus(String uid, String status) async {
    await firestore.collection('users').doc(uid).update({
      'membership_status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updateUserSubscription(String uid, String type) async {
    await firestore.collection('users').doc(uid).update({
      'subscription_type': type,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> uploadVideo({
    required String title,
    required String description,
    required String category,
    required String instructorName,
    required int durationSeconds,
    required Uint8List videoBytes,
    required String videoFileName,
    Uint8List? thumbBytes,
  }) async {
    // 1. Upload Video to Storage
    final videoRef = FirebaseStorage.instance
        .ref()
        .child('videos/${DateTime.now().millisecondsSinceEpoch}_$videoFileName');
    
    final uploadTask = await videoRef.putData(
      videoBytes,
      SettableMetadata(contentType: 'video/mp4'),
    );
    final videoUrl = await uploadTask.ref.getDownloadURL();

    // 2. Upload Thumbnail if provided
    String thumbnailUrl = 'https://picsum.photos/seed/pilates/800/600'; // Fallback
    if (thumbBytes != null) {
      final thumbRef = FirebaseStorage.instance
          .ref()
          .child('thumbnails/${DateTime.now().millisecondsSinceEpoch}_thumb.jpg');
      final thumbTask = await thumbRef.putData(
        thumbBytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      thumbnailUrl = await thumbTask.ref.getDownloadURL();
    }

    // 3. Save metadata to Firestore
    await firestore.collection('videos').add({
      'title': title,
      'description': description,
      'category': category,
      'instructorName': instructorName,
      'durationSeconds': durationSeconds,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
