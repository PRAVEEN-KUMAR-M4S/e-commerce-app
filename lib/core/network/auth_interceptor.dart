import 'package:dio/dio.dart';
import 'package:grocery_app/core/storage/session_storage.dart';

/// Reads the token that the auth repository saves at login.
String? readSavedAccessToken() => SessionStorage().accessToken;

/// Adds the saved login token to every request.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required String? Function() readToken})
      : _readToken = readToken;

  final String? Function() _readToken;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _readToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
