import 'dart:convert';

import 'package:grocery_app/utils/constants/api_logger.dart';
import 'package:http/http.dart' as http;

import '../../../utils/constants/api_constants.dart';
import '../models/user_model.dart';

/// A failed API call. [message] is safe to show to the user.
class AuthException implements Exception {
  const AuthException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Talks to the backend `/auth` endpoints. No UI and no storage here.
class AuthService {
  AuthService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 15);

  Future<EAppAuthSession> login({
    required String email,
    required String password,
  }) async {
    try {
      final body = await _post(EApiConstants.login, {
        'email': email.trim().toLowerCase(),
        'password': password,
      });
      return EAppAuthSession.fromJson(body);
    } on Exception catch (e, stackTrace) {
      print('ORIGINAL HTTP ERROR: $e');
      print('HTTP STACK TRACE: $stackTrace');

      throw AuthException(
        'Cannot reach server: $e',
      );
    }
  }

  Future<EAppAuthSession> signup({
    required String email,
    required String password,
    String? fullName,
  }) async {
    final body = await _post(EApiConstants.signup, {
      'email': email.trim().toLowerCase(),
      'password': password,
      'full_name': fullName?.trim().isEmpty ?? true ? null : fullName!.trim(),
    });
    return EAppAuthSession.fromJson(body);
  }

  Future<EAppAuthSession> refresh(String refreshToken) async {
    final body = await _post(EApiConstants.refresh, {
      'refresh_token': refreshToken,
    });
    return EAppAuthSession.fromJson(body);
  }

  Future<EAppUser> me(String accessToken) async {
    final body = await _get(EApiConstants.me, accessToken);
    return EAppUser.fromJson(body);
  }

  Future<void> logout(String accessToken) async {
    await _post(EApiConstants.logout, {}, accessToken: accessToken);
  }

  Future<Map<String, dynamic>> _post(
    String url,
    Map<String, dynamic> payload, {
    String? accessToken,
  }) async {
    final headers = _headers(accessToken);
    final stopwatch = Stopwatch()..start();

    ApiLogger.request(
      method: 'POST',
      url: url,
      headers: headers,
      body: payload,
    );

    try {
      final response = await _client
          .post(
            Uri.parse(url),
            headers: headers,
            body: jsonEncode(payload),
          )
          .timeout(_timeout);

      stopwatch.stop();

      ApiLogger.response(
        method: 'POST',
        url: url,
        statusCode: response.statusCode,
        responseBody: response.body,
        duration: stopwatch.elapsed,
      );

      return _result(response);
    } on AuthException {
      rethrow;
    } on Exception catch (e, stackTrace) {
      stopwatch.stop();

      ApiLogger.error(
        method: 'POST',
        url: url,
        error: e,
        stackTrace: stackTrace,
        duration: stopwatch.elapsed,
      );

      throw AuthException(
        'Cannot reach the server. Check the URL and your Wi-Fi.',
      );
    }
  }

  Future<Map<String, dynamic>> _get(String url, String accessToken) async {
    try {
      final response = await _client
          .get(Uri.parse(url), headers: _headers(accessToken))
          .timeout(_timeout);
      return _result(response);
    } on AuthException {
      rethrow;
    } on Exception {
      throw const AuthException(
        'Cannot reach the server. Check the URL and your Wi-Fi.',
      );
    }
  }

  Map<String, String> _headers(String? accessToken) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (accessToken != null) 'Authorization': 'Bearer $accessToken',
      };

  /// Returns the JSON object, or throws [AuthException] with the server detail.
  Map<String, dynamic> _result(http.Response response) {
    final body = _decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    throw AuthException(
      _detail(body) ?? 'Request failed (${response.statusCode})',
      statusCode: response.statusCode,
    );
  }

  Map<String, dynamic> _decode(String text) {
    if (text.isEmpty) return const {};
    try {
      final decoded = jsonDecode(text);
      return decoded is Map<String, dynamic> ? decoded : const {};
    } on FormatException {
      return const {};
    }
  }

  /// FastAPI sends `detail` as a string, or as a list for field errors.
  String? _detail(Map<String, dynamic> body) {
    final detail = body['detail'];
    if (detail is String && detail.isNotEmpty) return detail;
    if (detail is List) {
      final messages = detail
          .map((item) => item is Map ? '${item['msg'] ?? ''}' : '$item')
          .where((message) => message.isNotEmpty)
          .toList();
      if (messages.isNotEmpty) return messages.join(', ');
    }
    return null;
  }
}
