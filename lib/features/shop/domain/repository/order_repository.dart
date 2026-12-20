import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';

abstract interface class OrderRepository {
  /// Places an order from the server cart. The server clears the cart.
  Future<Either<Failure, EAppOrder>> placeOrder(EAppDelivery delivery);

  Future<Either<Failure, EAppOrderPage>> orders({
    int page = 1,
    int pageSize = 20,
  });

  Future<Either<Failure, EAppOrder>> order(String orderId);
}
