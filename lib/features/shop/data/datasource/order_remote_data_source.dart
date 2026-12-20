import 'package:grocery_app/core/network/get_request.dart';
import 'package:grocery_app/core/network/post_request.dart';
import 'package:grocery_app/features/shop/data/model/order_model.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';

/// The raw API calls of the shop feature: `/orders`.
/// The access token is added by AuthInterceptor.
abstract interface class OrderRemoteDataSource {
  Future<OrderModel> createOrder(DeliveryModel delivery);

  Future<OrderPageModel> orders({int page = 1, int pageSize = 20});

  Future<OrderModel> order(String orderId);
}

class OrderRemoteDataSourceImpl implements OrderRemoteDataSource {
  @override
  Future<OrderModel> createOrder(DeliveryModel delivery) async {
    final json = await postRequest(
      url: EApiConstants.orders,
      body: {'delivery': delivery.toJson()},
    );
    return OrderModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<OrderPageModel> orders({
    int page = 1,
    int pageSize = 20,
  }) async {
    final json = await getRequest(
      url: EApiConstants.orders,
      queryParameters: {'page': '$page', 'page_size': '$pageSize'},
    );
    return OrderPageModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<OrderModel> order(String orderId) async {
    final json = await getRequest(url: '${EApiConstants.orders}/$orderId');
    return OrderModel.fromJson(json as Map<String, dynamic>);
  }
}
