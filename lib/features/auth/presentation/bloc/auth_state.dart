import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';

/// The session of the whole app. Each state is one possible situation.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => const [];
}

/// A login or signup request is in progress.
final class AuthLoading extends AuthState {
  const AuthLoading();
}

/// A user is signed in. The saved session, or a new login, produced this.
final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated({required this.user, this.accessToken});

  final AuthUser user;
  final String? accessToken;

  @override
  List<Object?> get props => [user, accessToken];
}

/// No user is signed in. The app shows the login screen.
final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// The last login or signup failed. [message] says why.
final class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
