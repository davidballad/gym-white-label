import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

/// Firestore-serializable user model extending the domain entity.
class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.email,
    super.displayName,
    super.photoUrl,
    super.role,
    super.membershipStatus,
    super.subscriptionType,
  });

  /// Create from Firestore document snapshot.
  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      photoUrl: data['photoUrl'],
      role: data['role'] ?? 'member',
      membershipStatus: data['membership_status'] ?? 'pending',
      subscriptionType: data['subscription_type'] ?? 'none',
    );
  }

  /// Convert to Firestore-compatible map (for writing new user docs).
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'role': role,
      'membership_status': membershipStatus,
      'subscription_type': subscriptionType,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  /// Copy with overrides.
  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    String? role,
    String? membershipStatus,
    String? subscriptionType,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      membershipStatus: membershipStatus ?? this.membershipStatus,
      subscriptionType: subscriptionType ?? this.subscriptionType,
    );
  }
}
