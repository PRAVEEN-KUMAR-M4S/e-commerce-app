import 'dart:convert';

import 'package:grocery_app/features/payment/models/payment_status_model.dart';
import 'package:grocery_app/features/payment/models/payments_model.dart';
import 'package:grocery_app/features/shop/services/shop_service.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';
import 'package:grocery_app/utils/constants/api_logger.dart';
import 'package:http/http.dart' as http;

class PaymentService {
  final http.Client _client;

  PaymentService({http.Client? client}) : _client = client ?? http.Client();

  static const Duration _timeout = Duration(seconds: 20);
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// POST /orders/{orderId}/payment — the server makes the Razorpay order.
  Future<PaymentsModel> createPayment(String token, String orderId) async {
    final body = await _send(
      Uri.parse(EApiConstants.orderPayment(orderId)),
      token: token,
    );
    return PaymentsModel.fromMap(body);
  }

  /// POST /orders/{orderId}/payment/verify — the server checks the signature.
  Future<PaymentStatusModel> verifyPayment(
    String token,
    String orderId, {
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final body = await _send(
      Uri.parse(EApiConstants.orderPaymentVerify(orderId)),
      token: token,
      body: {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      },
    );
    return PaymentStatusModel.fromMap(body);
  }

  Future<Map<String, dynamic>> _send(
    Uri uri, {
    required String token,
    Map<String, dynamic>? body,
  }) async {
    final headers = {
      ..._jsonHeaders,
      'Authorization': 'Bearer $token',
    };
    final stopwatch = Stopwatch()..start();

    ApiLogger.request(
      method: 'POST',
      url: uri.toString(),
      headers: headers,
      body: body,
    );

    try {
      final response = await _client
          .post(uri, headers: headers, body: jsonEncode(body ?? {}))
          .timeout(_timeout);

      stopwatch.stop();
      ApiLogger.response(
        method: 'POST',
        url: uri.toString(),
        statusCode: response.statusCode,
        responseBody: response.body,
        duration: stopwatch.elapsed,
      );

      return _result(response);
    } on ShopException {
      rethrow;
    } on Exception catch (error, stackTrace) {
      stopwatch.stop();
      ApiLogger.error(
        method: 'POST',
        url: uri.toString(),
        error: error,
        stackTrace: stackTrace,
        duration: stopwatch.elapsed,
      );
      throw const ShopException(
        'Cannot reach the server. Check the URL and your Wi-Fi.',
      );
    }
  }

  Map<String, dynamic> _result(http.Response response) {
    final body = _decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    throw ShopException(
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
