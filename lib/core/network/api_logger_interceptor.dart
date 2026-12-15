import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:grocery_app/utils/constants/api_logger.dart';

/// Prints one request, its answer or its error, with the existing ApiLogger.
class ApiLoggerInterceptor extends Interceptor {
  static const String _stopwatchKey = 'api_stopwatch';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_stopwatchKey] = Stopwatch()..start();

    ApiLogger.request(
      method: options.method,
      url: options.uri.toString(),
      headers: options.headers.map((key, value) => MapEntry(key, '$value')),
      body: options.data is Map<String, dynamic>
          ? options.data as Map<String, dynamic>
          : null,
    );

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logResponse(response.requestOptions, response.statusCode ?? 0, response.data);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;

    if (response != null) {
      _logResponse(
        response.requestOptions,
        response.statusCode ?? 0,
        response.data,
      );
    } else {
      final stopwatch = _stopStopwatch(err.requestOptions);

      ApiLogger.error(
        method: err.requestOptions.method,
        url: err.requestOptions.uri.toString(),
        error: err,
        stackTrace: err.stackTrace,
        duration: stopwatch?.elapsed ?? Duration.zero,
      );
    }

    handler.next(err);
  }

  void _logResponse(RequestOptions options, int statusCode, dynamic data) {
    final stopwatch = _stopStopwatch(options);
    final text = data == null
        ? ''
        : data is String
            ? data
            : jsonEncode(data);

    ApiLogger.response(
      method: options.method,
      url: options.uri.toString(),
      statusCode: statusCode,
      responseBody: text,
      duration: stopwatch?.elapsed ?? Duration.zero,
    );
  }

  Stopwatch? _stopStopwatch(RequestOptions options) {
    final value = options.extra[_stopwatchKey];
    if (value is Stopwatch) {
      value.stop();
      return value;
    }
    return null;
  }
}
