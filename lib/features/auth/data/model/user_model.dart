import 'package:grocery_app/features/auth/domain/entities/auth_user.dart';

/// The user row from the API. It turns JSON into the domain entity.
class UserModel {
  const UserModel({
    required this.id,
    this.email,
    this.fullName,
    this.isAdmin = false,
  });

  final String id;
  final String? email;
  final String? fullName;
  final bool isAdmin;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      fullName: json['full_name'] as String?,
      isAdmin: json['is_admin'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'is_admin': isAdmin,
      };

  AuthUser toEntity() => AuthUser(
        id: id,
        email: email,
        fullName: fullName,
        isAdmin: isAdmin,
      );
}
