import 'package:equatable/equatable.dart';

/// Domain entity representing a user's subscription state.
class SubscriptionEntity extends Equatable {
  final String uid;
  final String membershipStatus;
  final String subscriptionType;

  const SubscriptionEntity({
    required this.uid,
    required this.membershipStatus,
    required this.subscriptionType,
  });

  bool get isActive => membershipStatus == 'active';
  bool get isPending => membershipStatus == 'pending';
  bool get isSuspended => membershipStatus == 'suspended';

  bool get hasGymKey =>
      isActive && (subscriptionType == 'gym_key' || subscriptionType == 'both');
  bool get hasPilatesPlus =>
      isActive &&
      (subscriptionType == 'pilates_plus' || subscriptionType == 'both');

  @override
  List<Object?> get props => [uid, membershipStatus, subscriptionType];
}
