import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/repository/shop_repository.dart';

class RemoveFromCartUsecase
    implements UseCase<Unit, RemoveFromCartParams> {
  final ShopRepository shopRepository;

  RemoveFromCartUsecase(this.shopRepository);

  @override
  Future<Either<Failure, Unit>> call(RemoveFromCartParams params) {
    return shopRepository.removeItem(params.productId);
  }
}

class RemoveFromCartParams {
  const RemoveFromCartParams({required this.productId});

  final String productId;
}
