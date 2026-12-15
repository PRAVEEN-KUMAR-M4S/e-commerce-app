import 'dart:convert';

class ApiLogger {
  static void request({
    required String method,
    required String url,
    required Map<String, String> headers,
    Map<String, dynamic>? body,
  }) {
    print('''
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
    print('''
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
    print('''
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
    final safeBody = Map<String, dynamic>.from(body);

    const sensitiveKeys = {
      'password',
      'refresh_token',
      'access_token',
      'token',
      'secret',
      'jwt_secret',
      'razorpay_key_secret',
    };

    void mask(Map<String, dynamic> data) {
      for (final key in data.keys.toList()) {
        final value = data[key];

        if (sensitiveKeys.contains(key.toLowerCase())) {
          data[key] = '***MASKED***';
        } else if (value is Map<String, dynamic>) {
          mask(value);
        }
      }
    }

    mask(safeBody);

    return const JsonEncoder.withIndent('  ').convert(safeBody);
  }

  static String _prettyJson(String body) {
    if (body.trim().isEmpty) return '<Empty response>';

    try {
      final decoded = jsonDecode(body);
      return const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (_) {
      return body;
    }
  }
}
