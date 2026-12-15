import 'package:grocery_app/features/auth/data/model/session_model.dart';
import 'package:grocery_app/core/network/post_request.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';

/// The raw API calls of the auth feature.
abstract interface class AuthRemoteDataSource {
  Future<SessionModel> login({required String email, required String password});
  Future<SessionModel> signUp({
    required String email,
    required String password,
    String? fullName,
  });
  Future<void> logout();
}

/// Calls the backend with the Dio layer. The token header, the logging and
/// the error handling come from the request functions.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  @override
  Future<SessionModel> login({
    required String email,
    required String password,
  }) async {
    final response = await postRequest(
      url: EApiConstants.login,
      body: {'email': email, 'password': password},
    );
    return SessionModel.fromJson(response as Map<String, dynamic>);
  }

  @override
  Future<SessionModel> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final response = await postRequest(
      url: EApiConstants.signup,
      body: {
        'email': email,
        'password': password,
        'full_name': fullName,
      },
    );
    return SessionModel.fromJson(response as Map<String, dynamic>);
  }

  @override
  Future<void> logout() async {
    await postRequest(url: EApiConstants.logout, body: const {});
  }
}
