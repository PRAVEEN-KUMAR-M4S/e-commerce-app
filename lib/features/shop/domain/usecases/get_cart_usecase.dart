import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/entities/cart.dart';
import 'package:grocery_app/features/shop/domain/repository/shop_repository.dart';

class GetCartUsecase implements UseCase<EAppCart, NoParams> {
  final ShopRepository shopRepository;

  GetCartUsecase(this.shopRepository);

  @override
  Future<Either<Failure, EAppCart>> call(NoParams params) {
    return shopRepository.cart();
  }
}
