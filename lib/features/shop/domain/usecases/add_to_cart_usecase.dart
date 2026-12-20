import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/entities/cart.dart';
import 'package:grocery_app/features/shop/domain/repository/shop_repository.dart';

class AddToCartUsecase implements UseCase<EAppCart, AddToCartParams> {
  final ShopRepository shopRepository;

  AddToCartUsecase(this.shopRepository);

  @override
  Future<Either<Failure, EAppCart>> call(AddToCartParams params) {
    return shopRepository.addItem(
      params.productId,
      quantity: params.quantity,
    );
  }
}

class AddToCartParams {
  const AddToCartParams({
    required this.productId,
    this.quantity = 1,
  });

  final String productId;
  final int quantity;
}
