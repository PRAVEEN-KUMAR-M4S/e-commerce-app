import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../utils/constants/api_constants.dart';
import '../../../utils/constants/api_logger.dart';
import '../models/order_model.dart';
import 'shop_service.dart' show ShopException;

/// Talks to the backend `/orders` endpoints. No UI and no storage here.
class OrderService {
  OrderService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 15);
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// Places an order from the server cart. The server clears the cart.
  Future<EAppOrder> createOrder(String token, EAppDelivery delivery) async {
    final body = await _send(
      'POST',
      Uri.parse(EApiConstants.orders),
      token: token,
      body: {'delivery': delivery.toJson()},
    );
    return EAppOrder.fromJson(body);
  }

  Future<EAppOrderPage> orders(
    String token, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse(EApiConstants.orders).replace(
      queryParameters: {'page': '$page', 'page_size': '$pageSize'},
    );
    final body = await _send('GET', uri, token: token);
    return EAppOrderPage.fromJson(body);
  }

  Future<EAppOrder> order(String token, String orderId) async {
    final body = await _send(
      'GET',
      Uri.parse('${EApiConstants.orders}/$orderId'),
      token: token,
    );
    return EAppOrder.fromJson(body);
  }

  Future<Map<String, dynamic>> _send(
    String method,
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
      method: method,
      url: uri.toString(),
      headers: headers,
      body: body,
    );

    try {
      final response = await (method == 'POST'
              ? _client.post(uri, headers: headers, body: jsonEncode(body ?? {}))
              : _client.get(uri, headers: headers))
          .timeout(_timeout);

      stopwatch.stop();
      ApiLogger.response(
        method: method,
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
        method: method,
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
