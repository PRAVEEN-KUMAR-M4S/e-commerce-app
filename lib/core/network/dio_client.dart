import 'package:dio/dio.dart';
import 'package:grocery_app/core/network/api_logger_interceptor.dart';
import 'package:grocery_app/core/network/auth_interceptor.dart';
import 'package:grocery_app/core/network/token_refresh_interceptor.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';

/// Gives the saved token to [AuthInterceptor]. A test can replace it.
String? Function() tokenReader = readSavedAccessToken;

/// Called after a token refresh or when the server ends the session.
/// initDependencies() sets both, so the BLoCs see the change.
Future<void> Function() onTokensRefreshed = _noop;
Future<void> Function() onSessionExpired = _noop;

Future<void> _noop() async {}

/// The one Dio object the whole app uses.
final Dio appDio = buildDio();

/// Builds a Dio with the base URL, timeouts and the interceptors.
Dio buildDio({
  String? Function()? readToken,
  SessionStorage? storage,
  Dio? refreshDio,
  Dio? retryDio,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: EApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ),
  );

  dio.interceptors.add(
    TokenRefreshInterceptor(
      storage: storage,
      baseUrl: EApiConstants.baseUrl,
      refreshUrl: EApiConstants.refresh,
      refreshDio: refreshDio,
      retryDio: retryDio,
      onSessionExpired: () => onSessionExpired(),
      onTokensRefreshed: () => onTokensRefreshed(),
    ),
  );
  dio.interceptors.add(
    AuthInterceptor(readToken: readToken ?? () => tokenReader()),
  );
  dio.interceptors.add(ApiLoggerInterceptor());

  return dio;
}
