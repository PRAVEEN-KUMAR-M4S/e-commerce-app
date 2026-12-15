import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../utils/constants/api_constants.dart';
import '../../../utils/constants/api_logger.dart';
import '../models/cart_model.dart';
import '../models/product_model.dart';

/// A failed shop API call. [message] is safe to show to the user.
class ShopException implements Exception {
  const ShopException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Talks to the backend `/products` and `/cart` endpoints.
/// No UI and no storage here. The caller passes the access token.
class ShopService {
  ShopService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration _timeout = Duration(seconds: 15);
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<EAppProductPage> products({
    String query = '',
    String? category,
    String sort = 'newest',
    int page = 1,
    int pageSize = 50,
  }) async {
    final params = <String, String>{
      'page': '$page',
      'page_size': '$pageSize',
      'sort': sort,
    };
    if (query.trim().isNotEmpty) params['q'] = query.trim();
    if (category != null && category.isNotEmpty) params['category'] = category;

    final uri = Uri.parse(EApiConstants.products)
        .replace(queryParameters: params);
    final body = await _send('GET', uri);
    return EAppProductPage.fromJson(body);
  }

  Future<EAppProduct> product(String id) async {
    final body = await _send('GET', Uri.parse(EApiConstants.product(id)));
    return EAppProduct.fromJson(body);
  }

  Future<EAppCart> cart(String token) async {
    final body = await _send('GET', Uri.parse(EApiConstants.cart), token: token);
    return EAppCart.fromJson(body);
  }

  Future<EAppCart> addItem(
    String token,
    String productId, {
    int quantity = 1,
  }) async {
    final body = await _send(
      'POST',
      Uri.parse(EApiConstants.cartItems),
      token: token,
      body: {'product_id': productId, 'quantity': quantity},
    );
    return EAppCart.fromJson(body);
  }

  Future<EAppCart> setQuantity(
    String token,
    String productId,
    int quantity,
  ) async {
    final body = await _send(
      'PUT',
      Uri.parse(EApiConstants.cartItem(productId)),
      token: token,
      body: {'quantity': quantity},
    );
    return EAppCart.fromJson(body);
  }

  /// Removes one item. The backend returns 204, so the caller reloads the cart.
  Future<void> removeItem(String token, String productId) async {
    await _send(
      'DELETE',
      Uri.parse(EApiConstants.cartItem(productId)),
      token: token,
    );
  }

  Future<void> clearCart(String token) async {
    await _send('DELETE', Uri.parse(EApiConstants.cart), token: token);
  }

  Future<Map<String, dynamic>> _send(
    String method,
    Uri uri, {
    String? token,
    Map<String, dynamic>? body,
  }) async {
    final headers = {
      ..._jsonHeaders,
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final stopwatch = Stopwatch()..start();

    ApiLogger.request(
      method: method,
      url: uri.toString(),
      headers: headers,
      body: body,
    );

    try {
      final response = await _request(method, uri, headers, body)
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

  Future<http.Response> _request(
    String method,
    Uri uri,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) {
    switch (method) {
      case 'POST':
        return _client.post(uri, headers: headers, body: jsonEncode(body ?? {}));
      case 'PUT':
        return _client.put(uri, headers: headers, body: jsonEncode(body ?? {}));
      case 'DELETE':
        return _client.delete(uri, headers: headers);
      default:
        return _client.get(uri, headers: headers);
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
