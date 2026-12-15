import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:grocery_app/core/error/exceptions.dart';

Never handleDioException(DioException error) {
  final response = error.response;

  if (response != null) {
    throw ServerException(
      _detail(response.data) ?? 'Request failed (${response.statusCode})',
      statusCode: response.statusCode,
    );
  }

  // Timeout, no connection, bad certificate, cancel or unknown error.
  throw const NetworkException();
}

/// Returns the decoded JSON. An empty body gives an empty map.
dynamic decodeBody(dynamic data) {
  if (data == null) return <String, dynamic>{};

  if (data is String) {
    if (data.trim().isEmpty) return <String, dynamic>{};
    try {
      return jsonDecode(data);
    } on FormatException {
      return <String, dynamic>{};
    }
  }

  return data;
}

/// FastAPI sends `detail` as a string, or as a list for field errors.
String? _detail(dynamic data) {
  if (data is! Map) return null;

  final detail = data['detail'];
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
