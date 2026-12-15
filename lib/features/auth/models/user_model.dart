/// The account returned by the backend.
class EAppUser {
  const EAppUser({
    required this.id,
    this.email,
    this.fullName,
    this.isAdmin = false,
  });

  final String id;
  final String? email;
  final String? fullName;
  final bool isAdmin;

  factory EAppUser.fromJson(Map<String, dynamic> json) {
    return EAppUser(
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
}

/// A token pair plus the account it belongs to.
class EAppAuthSession {
  const EAppAuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final EAppUser user;

  factory EAppAuthSession.fromJson(Map<String, dynamic> json) {
    return EAppAuthSession(
      accessToken: json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
      expiresIn: json['expires_in'] as int? ?? 0,
      user: EAppUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
