import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/subscription_model.dart';

/// Contract for subscription data operations.
abstract class SubscriptionDatasource {
  Future<SubscriptionModel> getUserSubscription(String uid);
  Stream<SubscriptionModel> watchUserSubscription(String uid);
}

/// Firestore implementation.
class SubscriptionDatasourceImpl implements SubscriptionDatasource {
  final FirebaseFirestore firestore;

  SubscriptionDatasourceImpl({required this.firestore});

  @override
  Future<SubscriptionModel> getUserSubscription(String uid) async {
    final doc = await firestore.collection('users').doc(uid).get();
    if (!doc.exists) {
      throw Exception('User document not found');
    }
    return SubscriptionModel.fromFirestore(doc);
  }

  @override
  Stream<SubscriptionModel> watchUserSubscription(String uid) {
    return firestore.collection('users').doc(uid).snapshots().map(
          (doc) => SubscriptionModel.fromFirestore(doc),
        );
  }
}
