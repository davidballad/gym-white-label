import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

/// Auth BLoC states.
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state — auth not yet checked.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Loading — auth operation in progress.
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Authenticated — user is signed in.
class Authenticated extends AuthState {
  final UserEntity user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// Unauthenticated — no user signed in.
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// Auth error — operation failed.
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
