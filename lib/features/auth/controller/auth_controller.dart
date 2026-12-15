import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Holds the session, calls [AuthService], and saves the tokens on the device.
class AuthController extends GetxController {
  AuthController({AuthService? service}) : _service = service ?? AuthService();

  final AuthService _service;
  final GetStorage _storage = GetStorage();

  static const String _accessKey = 'access_token';
  static const String _refreshKey = 'refresh_token';
  static const String _userKey = 'auth_user';

  final Rxn<EAppUser> user = Rxn<EAppUser>();
  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();

  String? get accessToken => _storage.read<String>(_accessKey);

  bool get isLoggedIn => accessToken != null;

  @override
  void onInit() {
    super.onInit();
    final cached = _storage.read(_userKey);
    if (cached is Map) {
      user.value = EAppUser.fromJson(Map<String, dynamic>.from(cached));
    }
  }

  Future<bool> login({required String email, required String password}) {
    return _run(() => _service.login(email: email, password: password));
  }

  Future<bool> signup({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _run(
      () => _service.signup(
        email: email,
        password: password,
        fullName: fullName,
      ),
    );
  }

  Future<void> logout() async {
    final token = accessToken;
    if (token != null) {
      try {
        await _service.logout(token);
      } on AuthException {
        // The server may be offline. Local logout still works.
      }
    }
    await _clearSession();
  }

  Future<bool> _run(Future<EAppAuthSession> Function() call) async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final session = await call();
      await _saveSession(session);
      return true;
    } on AuthException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please try again.';
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _saveSession(EAppAuthSession session) async {
    await _storage.write(_accessKey, session.accessToken);
    await _storage.write(_refreshKey, session.refreshToken);
    await _storage.write(_userKey, session.user.toJson());
    user.value = session.user;
  }

  Future<void> _clearSession() async {
    await _storage.remove(_accessKey);
    await _storage.remove(_refreshKey);
    await _storage.remove(_userKey);
    user.value = null;
  }
}
