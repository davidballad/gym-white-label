import 'package:equatable/equatable.dart';

/// Base failure class for domain-layer error handling.
abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Firebase Auth failures
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Firestore data failures
class FirestoreFailure extends Failure {
  const FirestoreFailure(super.message);
}

/// Network connectivity failures
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

/// Permission / access denied failures
class AccessDeniedFailure extends Failure {
  const AccessDeniedFailure(
      [super.message = 'You do not have access to this content.']);
}
