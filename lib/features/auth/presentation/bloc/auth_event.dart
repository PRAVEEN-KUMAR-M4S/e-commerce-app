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
