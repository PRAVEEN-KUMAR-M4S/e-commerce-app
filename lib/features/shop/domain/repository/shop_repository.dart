import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/features/shop/domain/entities/cart.dart';
import 'package:grocery_app/features/shop/domain/entities/product.dart';

abstract interface class ShopRepository {
  Future<Either<Failure, EAppProductPage>> products({
    String query = '',
    String? category,
    String sort = 'newest',
    int page = 1,
    int pageSize = 50,
  });

  Future<Either<Failure, EAppCart>> cart();

  Future<Either<Failure, EAppCart>> addItem(
    String productId, {
    int quantity = 1,
  });

  Future<Either<Failure, EAppCart>> setQuantity(
    String productId,
    int quantity,
  );

  Future<Either<Failure, Unit>> removeItem(String productId);

  Future<Either<Failure, Unit>> clearCart();
}
