import 'package:grocery_app/core/error/exceptions.dart';
import 'package:grocery_app/core/network/get_request.dart';
import 'package:grocery_app/core/network/post_request.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';

import '../models/order_model.dart';
import 'shop_service.dart' show ShopException;

/// Talks to the backend `/orders` endpoints. No UI and no storage here.
/// The access token is added by AuthInterceptor.
class OrderService {
  /// Places an order from the server cart. The server clears the cart.
  Future<EAppOrder> createOrder(EAppDelivery delivery) async {
    final json = await _call(
      () => postRequest(
        url: EApiConstants.orders,
        body: {'delivery': delivery.toJson()},
      ),
    );
    return EAppOrder.fromJson(json as Map<String, dynamic>);
  }

  Future<EAppOrderPage> orders({
    int page = 1,
    int pageSize = 20,
  }) async {
    final json = await _call(
      () => getRequest(
        url: EApiConstants.orders,
        queryParameters: {'page': '$page', 'page_size': '$pageSize'},
      ),
    );
    return EAppOrderPage.fromJson(json as Map<String, dynamic>);
  }

  Future<EAppOrder> order(String orderId) async {
    final json = await _call(
      () => getRequest(url: '${EApiConstants.orders}/$orderId'),
    );
    return EAppOrder.fromJson(json as Map<String, dynamic>);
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
