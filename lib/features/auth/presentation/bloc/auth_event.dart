import 'package:equatable/equatable.dart';

/// What happens to the app session.
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

/// Login or signup saved a new session. Read it from the device again.
final class AuthSessionRefreshed extends AuthEvent {
  const AuthSessionRefreshed();
}

/// The user pressed "Sign out".
final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// The user pressed "Sign in".
final class AuthLogin extends AuthEvent {
  final String email;
  final String password;

  const AuthLogin({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

/// The user pressed "Create account".
final class AuthSignup extends AuthEvent {
  final String email;
  final String password;
  final String? fullName;

  const AuthSignup({
    required this.email,
    required this.password,
    this.fullName,
  });

  @override
  List<Object?> get props => [email, password, fullName];
}
