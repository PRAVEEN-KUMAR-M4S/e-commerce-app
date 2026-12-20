import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';

enum AuthStatus { loading, authenticated, unauthenticated, failure }

/// The session of the whole app: who is signed in and with which token.
///
/// The login and signup screens also read it: [loading] disables the button,
/// [failure] shows [message], and [authenticated] opens the home screen.
class AuthState extends Equatable {
  const AuthState({
    required this.status,
    this.user,
    this.accessToken,
    this.message,
  });

  final AuthStatus status;
  final AuthUser? user;
  final String? accessToken;
  final String? message;

  bool get isLoggedIn => status == AuthStatus.authenticated;

  bool get isLoading => status == AuthStatus.loading;

  @override
  List<Object?> get props => [status, user, accessToken, message];
}
