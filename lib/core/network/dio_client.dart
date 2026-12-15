import 'package:dio/dio.dart';
import 'package:grocery_app/core/network/api_logger_interceptor.dart';
import 'package:grocery_app/core/network/auth_interceptor.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';

/// Gives the saved token to [AuthInterceptor]. A test can replace it.
String? Function() tokenReader = readSavedAccessToken;

/// The one Dio object the whole app uses.
final Dio appDio = buildDio();

/// Builds a Dio with the base URL, timeouts and the two interceptors.
Dio buildDio({String? Function()? readToken}) {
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
    AuthInterceptor(readToken: readToken ?? () => tokenReader()),
  );
  dio.interceptors.add(ApiLoggerInterceptor());

  return dio;
}
