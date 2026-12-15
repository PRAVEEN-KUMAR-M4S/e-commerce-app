import 'package:equatable/equatable.dart';

/// A user account. It has no JSON and no Flutter code.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    this.email,
    this.fullName,
    this.isAdmin = false,
  });

  final String id;
  final String? email;
  final String? fullName;
  final bool isAdmin;

  String get displayName {
    final name = fullName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    return email ?? 'Guest';
  }

  @override
  List<Object?> get props => [id, email, fullName, isAdmin];
}
