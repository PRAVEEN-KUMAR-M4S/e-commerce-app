import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';

enum SignupStatus { initial, loading, success, failure }

/// What the signup screen shows.
class SignupState extends Equatable {
  const SignupState({
    this.status = SignupStatus.initial,
    this.user,
    this.message,
  });

  final SignupStatus status;
  final AuthUser? user;
  final String? message;

  bool get isLoading => status == SignupStatus.loading;

  @override
  List<Object?> get props => [status, user, message];
}
