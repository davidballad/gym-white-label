import 'package:equatable/equatable.dart';

/// Admin view of a user — includes all fields an admin needs to manage.
class AdminUserEntity extends Equatable {
  final String uid;
  final String email;
  final String? displayName;
  final String role;
  final String membershipStatus;
  final String subscriptionType;

  const AdminUserEntity({
    required this.uid,
    required this.email,
    this.displayName,
    this.role = 'member',
    this.membershipStatus = 'pending',
    this.subscriptionType = 'none',
  });

  String get statusLabel {
    switch (membershipStatus) {
      case 'active':
        return 'Active';
      case 'suspended':
        return 'Suspended';
      case 'pending':
      default:
        return 'Pending';
    }
  }

  String get subscriptionLabel {
    switch (subscriptionType) {
      case 'gym_key':
        return 'Gym Key';
      case 'pilates_plus':
        return 'Pilates Plus';
      case 'both':
        return 'Gym Key + Pilates';
      case 'none':
      default:
        return 'None';
    }
  }

  @override
  List<Object?> get props => [
        uid,
        email,
        displayName,
        role,
        membershipStatus,
        subscriptionType,
      ];
}
