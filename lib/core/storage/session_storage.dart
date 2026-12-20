import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_storage/get_storage.dart';

/// Saves the login on the device.
///
/// The tokens live in secure storage (Android Keystore). A copy stays in memory
/// so the app can read the token without waiting. The user row stays in
/// GetStorage, because it holds no secret.
class SessionStorage {
  SessionStorage({GetStorage? storage, FlutterSecureStorage? secureStorage})
      : _storage = storage ?? GetStorage(),
        _secure = secureStorage ?? const FlutterSecureStorage();

  final GetStorage _storage;
  final FlutterSecureStorage _secure;

  static const String accessKey = 'access_token';
  static const String refreshKey = 'refresh_token';
  static const String userKey = 'auth_user';

  // Shared by every instance, so the network layer and the BLoCs see the same
  // tokens. Call [init] once at startup.
  static String? _accessToken;
  static String? _refreshToken;

  String? get accessToken => _accessToken;

  String? get refreshToken => _refreshToken;

  bool get isLoggedIn => _accessToken != null;

  /// The saved user row as JSON. Returns null when no user is saved.
  Map<String, dynamic>? readUser() {
    final cached = _storage.read(userKey);
    if (cached is Map) return Map<String, dynamic>.from(cached);
    return null;
  }

  /// Loads the tokens from secure storage. Call it once in main().
  ///
  /// Tokens saved by the old version in GetStorage are moved to secure
  /// storage and removed from GetStorage, so old sessions keep working.
  Future<void> init() async {
    _accessToken = await _secure.read(key: accessKey);
    _refreshToken = await _secure.read(key: refreshKey);

    if (_accessToken == null && _refreshToken == null) {
      final oldAccess = _storage.read<String>(accessKey);
      final oldRefresh = _storage.read<String>(refreshKey);
      if (oldAccess != null) {
        await _secure.write(key: accessKey, value: oldAccess);
        _accessToken = oldAccess;
      }
      if (oldRefresh != null) {
        await _secure.write(key: refreshKey, value: oldRefresh);
        _refreshToken = oldRefresh;
      }
      if (oldAccess != null || oldRefresh != null) {
        await _storage.remove(accessKey);
        await _storage.remove(refreshKey);
      }
    }
  }

  Future<void> save({
    required String accessToken,
    required String refreshToken,
    required Map<String, dynamic> user,
  }) async {
    await saveTokens(accessToken: accessToken, refreshToken: refreshToken);
    await _storage.write(userKey, user);
  }

  /// Saves a new token pair, for example after a refresh.
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await _secure.write(key: accessKey, value: accessToken);
    await _secure.write(key: refreshKey, value: refreshToken);
  }

  Future<void> clear() async {
    _accessToken = null;
    _refreshToken = null;
    await _secure.delete(key: accessKey);
    await _secure.delete(key: refreshKey);
    await _storage.remove(userKey);
    // Remove old keys in case a move to secure storage did not finish.
    await _storage.remove(accessKey);
    await _storage.remove(refreshKey);
  }
}
