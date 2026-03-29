import 'package:equatable/equatable.dart';

/// Core user entity used across the app.
class UserEntity extends Equatable {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String role; // "member" | "admin"
  final String membershipStatus; // "pending" | "active" | "suspended"
  final String subscriptionType; // "gym_key" | "pilates_plus" | "both" | "none"

  const UserEntity({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.role = 'member',
    this.membershipStatus = 'pending',
    this.subscriptionType = 'none',
  });

  bool get isAdmin => role == 'admin';
  bool get isActive => membershipStatus == 'active';
  bool get hasGymKey =>
      isActive && (subscriptionType == 'gym_key' || subscriptionType == 'both');
  bool get hasPilatesPlus =>
      isActive &&
      (subscriptionType == 'pilates_plus' || subscriptionType == 'both');

  @override
  List<Object?> get props => [
        uid,
        email,
        displayName,
        photoUrl,
        role,
        membershipStatus,
        subscriptionType,
      ];
}
