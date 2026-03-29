import '../entities/subscription_entity.dart';
import '../repositories/subscription_repository.dart';

/// Use case to check a user's access level.
class CheckAccess {
  final SubscriptionRepository repository;

  CheckAccess(this.repository);

  Stream<SubscriptionEntity> call(String uid) {
    return repository.watchUserSubscription(uid);
  }
}
