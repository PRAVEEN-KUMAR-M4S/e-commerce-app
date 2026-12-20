import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/entities/cart.dart';
import 'package:grocery_app/features/shop/domain/repository/shop_repository.dart';

class SetCartQuantityUsecase
    implements UseCase<EAppCart, SetCartQuantityParams> {
  final ShopRepository shopRepository;

  SetCartQuantityUsecase(this.shopRepository);

  @override
  Future<Either<Failure, EAppCart>> call(SetCartQuantityParams params) {
    return shopRepository.setQuantity(params.productId, params.quantity);
  }
}

class SetCartQuantityParams {
  const SetCartQuantityParams({
    required this.productId,
    required this.quantity,
  });

  final String productId;
  final int quantity;
}
