import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:grocery_app/core/storage/session_storage.dart';

/// Renews the access token once when a request gets 401.
///
/// It is a [QueuedInterceptor], so parallel 401 answers wait in line and only
/// one refresh call runs. The server rotates the refresh token, so two calls
/// with the same token would fail.
class TokenRefreshInterceptor extends QueuedInterceptor {
  TokenRefreshInterceptor({
    SessionStorage? storage,
    required String baseUrl,
    required String refreshUrl,
    required FutureOr<void> Function() onSessionExpired,
    required FutureOr<void> Function() onTokensRefreshed,
    Dio? refreshDio,
    Dio? retryDio,
  })  : _storage = storage,
        _refreshUrl = refreshUrl,
        _onSessionExpired = onSessionExpired,
        _onTokensRefreshed = onTokensRefreshed,
        _refreshDio = refreshDio ?? _plainDio(baseUrl),
        _retryDio = retryDio ?? _plainDio(baseUrl);

  static const String _retriedKey = 'auth_retried';

  SessionStorage? _storage;
  final String _refreshUrl;
  final FutureOr<void> Function() _onSessionExpired;
  final FutureOr<void> Function() _onTokensRefreshed;
  final Dio _refreshDio;
  final Dio _retryDio;

  static Dio _plainDio(String baseUrl) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }

  bool _isAuthCall(String path) {
    return path.endsWith('/auth/login') ||
        path.endsWith('/auth/signup') ||
        path.endsWith('/auth/refresh') ||
        path.endsWith('/auth/logout');
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final shouldTry = err.response?.statusCode == 401 &&
        options.extra[_retriedKey] != true &&
        !_isAuthCall(options.path);

    if (!shouldTry) {
      handler.next(err);
      return;
    }

    final refreshToken = _tokens.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      await _expire();
      handler.next(err);
      return;
    }

    try {
      final response = await _refreshDio.post(
        _refreshUrl,
        data: {'refresh_token': refreshToken},
      );
      final data = _decode(response.data);
      final access = data?['access_token'];
      final refresh = data?['refresh_token'];
      if (access is! String ||
          refresh is! String ||
          access.isEmpty ||
          refresh.isEmpty) {
        await _expire();
        handler.next(err);
        return;
      }

      await _tokens.saveTokens(accessToken: access, refreshToken: refresh);
      await _onTokensRefreshed();

      options.extra[_retriedKey] = true;
      options.headers['Authorization'] = 'Bearer $access';
      final retried = await _retryDio.fetch<dynamic>(options);
      handler.resolve(retried);
    } on DioException catch (error) {
      // Only a clear "no" from the server ends the session. A network error
      // leaves the saved tokens in place for the next try.
      final status = error.response?.statusCode;
      if (status == 401 || status == 403) {
        await _expire();
      }
      handler.next(err);
    } catch (_) {
      await _expire();
      handler.next(err);
    }
  }

  Map<String, dynamic>? _decode(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
    if (data is String && data.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } on FormatException {
        return null;
      }
    }
    return null;
  }

  /// Built on first use, so tests that never refresh do not touch storage.
  SessionStorage get _tokens => _storage ??= SessionStorage();

  Future<void> _expire() async {
    await _tokens.clear();
    await _onSessionExpired();
  }
}
