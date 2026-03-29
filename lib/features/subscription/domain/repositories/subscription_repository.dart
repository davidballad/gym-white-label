import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/subscription_entity.dart';

/// Abstract subscription repository.
abstract class SubscriptionRepository {
  Future<Either<Failure, SubscriptionEntity>> getUserSubscription(String uid);
  Stream<SubscriptionEntity> watchUserSubscription(String uid);
}
