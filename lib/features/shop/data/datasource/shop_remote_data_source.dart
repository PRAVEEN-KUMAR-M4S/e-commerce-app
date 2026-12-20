import 'package:grocery_app/core/network/delete_request.dart';
import 'package:grocery_app/core/network/get_request.dart';
import 'package:grocery_app/core/network/post_request.dart';
import 'package:grocery_app/core/network/put_request.dart';
import 'package:grocery_app/features/shop/data/model/cart_model.dart';
import 'package:grocery_app/features/shop/data/model/product_model.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';

/// The raw API calls of the shop feature: `/products` and `/cart`.
/// The access token is added by AuthInterceptor.
abstract interface class ShopRemoteDataSource {
  Future<ProductPageModel> products({
    String query = '',
    String? category,
    String sort = 'newest',
    int page = 1,
    int pageSize = 50,
  });

  Future<CartModel> cart();

  Future<CartModel> addItem(String productId, {int quantity = 1});

  Future<CartModel> setQuantity(String productId, int quantity);

  /// Removes one item. The backend returns 204, so the caller reloads the cart.
  Future<void> removeItem(String productId);

  Future<void> clearCart();
}

class ShopRemoteDataSourceImpl implements ShopRemoteDataSource {
  @override
  Future<ProductPageModel> products({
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

    final json = await getRequest(
      url: EApiConstants.products,
      queryParameters: params,
    );
    return ProductPageModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<CartModel> cart() async {
    final json = await getRequest(url: EApiConstants.cart);
    return CartModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<CartModel> addItem(String productId, {int quantity = 1}) async {
    final json = await postRequest(
      url: EApiConstants.cartItems,
      body: {'product_id': productId, 'quantity': quantity},
    );
    return CartModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<CartModel> setQuantity(String productId, int quantity) async {
    final json = await putRequest(
      url: EApiConstants.cartItem(productId),
      body: {'quantity': quantity},
    );
    return CartModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<void> removeItem(String productId) async {
    await deleteRequest(url: EApiConstants.cartItem(productId));
  }

  @override
  Future<void> clearCart() async {
    await deleteRequest(url: EApiConstants.cart);
  }
}
