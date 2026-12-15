import 'package:equatable/equatable.dart';

/// What happens on the signup screen.
sealed class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object?> get props => const [];
}

/// The user pressed "Create account".
final class SignupSubmitted extends SignupEvent {
  const SignupSubmitted({
    required this.email,
    required this.password,
    this.fullName,
  });

  final String email;
  final String password;
  final String? fullName;

  @override
  List<Object?> get props => [email, password, fullName];
}
