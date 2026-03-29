import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/subscription_entity.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_datasource.dart';

/// Concrete implementation of [SubscriptionRepository].
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionDatasource datasource;

  SubscriptionRepositoryImpl({required this.datasource});

  @override
  Future<Either<Failure, SubscriptionEntity>> getUserSubscription(
      String uid) async {
    try {
      final sub = await datasource.getUserSubscription(uid);
      return Right(sub);
    } catch (e) {
      return Left(FirestoreFailure(e.toString()));
    }
  }

  @override
  Stream<SubscriptionEntity> watchUserSubscription(String uid) {
    return datasource.watchUserSubscription(uid);
  }
}
