import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/subscription_entity.dart';

/// Firestore-serializable subscription model.
class SubscriptionModel extends SubscriptionEntity {
  const SubscriptionModel({
    required super.uid,
    required super.membershipStatus,
    required super.subscriptionType,
  });

  factory SubscriptionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SubscriptionModel(
      uid: doc.id,
      membershipStatus: data['membership_status'] ?? 'pending',
      subscriptionType: data['subscription_type'] ?? 'none',
    );
  }
}
