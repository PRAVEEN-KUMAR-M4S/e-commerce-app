import 'package:get_storage/get_storage.dart';

/// Saves the login on the device. The keys are the same as before, so an
/// old session still works after this change.
class SessionStorage {
  SessionStorage({GetStorage? storage}) : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  static const String accessKey = 'access_token';
  static const String refreshKey = 'refresh_token';
  static const String userKey = 'auth_user';

  String? get accessToken => _storage.read<String>(accessKey);

  String? get refreshToken => _storage.read<String>(refreshKey);

  bool get isLoggedIn => accessToken != null;

  /// The saved user row as JSON. Returns null when no user is saved.
  Map<String, dynamic>? readUser() {
    final cached = _storage.read(userKey);
    if (cached is Map) return Map<String, dynamic>.from(cached);
    return null;
  }

  Future<void> save({
    required String accessToken,
    required String refreshToken,
    required Map<String, dynamic> user,
  }) async {
    await _storage.write(accessKey, accessToken);
    await _storage.write(refreshKey, refreshToken);
    await _storage.write(userKey, user);
  }

  Future<void> clear() async {
    await _storage.remove(accessKey);
    await _storage.remove(refreshKey);
    await _storage.remove(userKey);
  }
}
