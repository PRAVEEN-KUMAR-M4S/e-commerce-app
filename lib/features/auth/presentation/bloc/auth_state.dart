import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';

enum AuthStatus { authenticated, unauthenticated }

/// The session of the whole app: who is signed in and with which token.
class AuthState extends Equatable {
  const AuthState({
    required this.status,
    this.user,
    this.accessToken,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? accessToken;

  bool get isLoggedIn => status == AuthStatus.authenticated;

  @override
  List<Object?> get props => [status, user, accessToken];
}
