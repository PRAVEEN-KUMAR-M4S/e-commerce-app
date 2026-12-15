import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';

enum LoginStatus { initial, loading, success, failure }

/// What the login screen shows.
class LoginState extends Equatable {
  const LoginState({
    this.status = LoginStatus.initial,
    this.user,
    this.message,
  });

  final LoginStatus status;
  final AuthUser? user;
  final String? message;

  bool get isLoading => status == LoginStatus.loading;

  @override
  List<Object?> get props => [status, user, message];
}
