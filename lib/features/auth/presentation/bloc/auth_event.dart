import 'package:equatable/equatable.dart';

/// Auth BLoC events.
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// App started — check auth state.
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Sign in with email/password.
class SignInRequested extends AuthEvent {
  final String email;
  final String password;

  const SignInRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

/// Register with email/password/name.
class SignUpRequested extends AuthEvent {
  final String email;
  final String password;
  final String name;

  const SignUpRequested({
    required this.email,
    required this.password,
    required this.name,
  });

  @override
  List<Object?> get props => [email, password, name];
}

/// Sign out.
class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}
