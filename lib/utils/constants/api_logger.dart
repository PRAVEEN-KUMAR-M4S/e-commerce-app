import 'dart:convert';

import 'package:flutter/foundation.dart';

class ApiLogger {
  static const Set<String> _sensitiveKeys = {
    'password',
    'current_password',
    'new_password',
    'refresh_token',
    'access_token',
    'token',
    'secret',
    'jwt_secret',
    'razorpay_key_secret',
    'razorpay_signature',
  };

  static void request({
    required String method,
    required String url,
    required Map<String, String> headers,
    Map<String, dynamic>? body,
  }) {
    if (!kDebugMode) return;

    debugPrint('''
════════════════════════════════════════
🚀 API REQUEST
════════════════════════════════════════
Method       : $method
URL          : $url
Time         : ${DateTime.now()}

Headers:
${_formatHeaders(headers)}

${body != null ? 'Body:\n${_formatBody(body)}' : ''}
════════════════════════════════════════
''');
  }

  static void response({
    required String method,
    required String url,
    required int statusCode,
    required String responseBody,
    required Duration duration,
  }) {
    if (!kDebugMode) return;

    debugPrint('''
════════════════════════════════════════
📥 API RESPONSE
════════════════════════════════════════
Method       : $method
URL          : $url
Status Code  : $statusCode
Duration     : ${duration.inMilliseconds} ms
Time         : ${DateTime.now()}

Response:
${_prettyJson(responseBody)}
════════════════════════════════════════
''');
  }

  static void error({
    required String method,
    required String url,
    required Object error,
    required StackTrace stackTrace,
    required Duration duration,
  }) {
    if (!kDebugMode) return;

    debugPrint('''
════════════════════════════════════════
❌ API ERROR
════════════════════════════════════════
Method       : $method
URL          : $url
Duration     : ${duration.inMilliseconds} ms
Error Type   : ${error.runtimeType}
Error        : $error

Stack Trace:
$stackTrace
════════════════════════════════════════
''');
  }

  static String _formatHeaders(Map<String, String> headers) {
    final safeHeaders = Map<String, String>.from(headers);

    for (final key in safeHeaders.keys.toList()) {
      if (key.toLowerCase() == 'authorization') {
        safeHeaders[key] = 'Bearer ***MASKED***';
      }
    }

    return const JsonEncoder.withIndent('  ').convert(safeHeaders);
  }

  static String _formatBody(Map<String, dynamic> body) {
    return const JsonEncoder.withIndent('  ').convert(_mask(body));
  }

  /// Copies the value and hides sensitive keys at every level.
  static dynamic _mask(dynamic value) {
    if (value is Map) {
      final result = <String, dynamic>{};
      value.forEach((key, item) {
        final name = '$key';
        result[name] = _sensitiveKeys.contains(name.toLowerCase())
            ? '***MASKED***'
            : _mask(item);
      });
      return result;
    }
    if (value is List) {
      return value.map(_mask).toList();
    }
    return value;
  }

  static String _prettyJson(String body) {
    if (body.trim().isEmpty) return '<Empty response>';

    try {
      final decoded = jsonDecode(body);
      return const JsonEncoder.withIndent('  ').convert(_mask(decoded));
    } catch (_) {
      return body;
    }
  }
}
