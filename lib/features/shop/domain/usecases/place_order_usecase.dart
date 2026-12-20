import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';
import 'package:grocery_app/features/shop/domain/repository/order_repository.dart';

class PlaceOrderUsecase implements UseCase<EAppOrder, PlaceOrderParams> {
  final OrderRepository orderRepository;

  PlaceOrderUsecase(this.orderRepository);

  @override
  Future<Either<Failure, EAppOrder>> call(PlaceOrderParams params) {
    return orderRepository.placeOrder(params.delivery);
  }
}

class PlaceOrderParams {
  const PlaceOrderParams({required this.delivery});

  final EAppDelivery delivery;
}
