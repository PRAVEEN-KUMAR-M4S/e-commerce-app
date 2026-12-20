import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/repository/shop_repository.dart';

class ClearCartUsecase implements UseCase<Unit, NoParams> {
  final ShopRepository shopRepository;

  ClearCartUsecase(this.shopRepository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) {
    return shopRepository.clearCart();
  }
}
