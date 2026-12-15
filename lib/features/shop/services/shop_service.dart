import 'package:grocery_app/core/error/exceptions.dart';
import 'package:grocery_app/core/network/delete_request.dart';
import 'package:grocery_app/core/network/get_request.dart';
import 'package:grocery_app/core/network/post_request.dart';
import 'package:grocery_app/core/network/put_request.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';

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
/// No UI and no storage here. The access token is added by AuthInterceptor.
class ShopService {
  Future<EAppProductPage> products({
    String query = '',
    String? category,
    String sort = 'newest',
    int page = 1,
    int pageSize = 50,
  }) async {
    final params = <String, dynamic>{
      'page': '$page',
      'page_size': '$pageSize',
      'sort': sort,
    };
    if (query.trim().isNotEmpty) params['q'] = query.trim();
    if (category != null && category.isNotEmpty) params['category'] = category;

    final json = await _call(
      () => getRequest(
        url: EApiConstants.products,
        queryParameters: params,
      ),
    );
    return EAppProductPage.fromJson(json as Map<String, dynamic>);
  }

  Future<EAppProduct> product(String id) async {
    final json = await _call(
      () => getRequest(url: EApiConstants.product(id)),
    );
    return EAppProduct.fromJson(json as Map<String, dynamic>);
  }

  Future<EAppCart> cart() async {
    final json = await _call(
      () => getRequest(url: EApiConstants.cart),
    );
    return EAppCart.fromJson(json as Map<String, dynamic>);
  }

  Future<EAppCart> addItem(
    String productId, {
    int quantity = 1,
  }) async {
    final json = await _call(
      () => postRequest(
        url: EApiConstants.cartItems,
        body: {'product_id': productId, 'quantity': quantity},
      ),
    );
    return EAppCart.fromJson(json as Map<String, dynamic>);
  }

  Future<EAppCart> setQuantity(String productId, int quantity) async {
    final json = await _call(
      () => putRequest(
        url: EApiConstants.cartItem(productId),
        body: {'quantity': quantity},
      ),
    );
    return EAppCart.fromJson(json as Map<String, dynamic>);
  }

  /// Removes one item. The backend returns 204, so the caller reloads the cart.
  Future<void> removeItem(String productId) async {
    await _call(() => deleteRequest(url: EApiConstants.cartItem(productId)));
  }

  Future<void> clearCart() async {
    await _call(() => deleteRequest(url: EApiConstants.cart));
  }

  /// Runs one request and turns its error into [ShopException].
  Future<dynamic> _call(Future<dynamic> Function() request) async {
    try {
      return await request();
    } on ServerException catch (error) {
      throw ShopException(error.message, statusCode: error.statusCode);
    } on NetworkException catch (error) {
      throw ShopException(error.message);
    }
  }
}
