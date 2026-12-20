import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';
import 'package:grocery_app/features/shop/domain/repository/order_repository.dart';

class GetOrderUsecase implements UseCase<EAppOrder, GetOrderParams> {
  final OrderRepository orderRepository;

  GetOrderUsecase(this.orderRepository);

  @override
  Future<Either<Failure, EAppOrder>> call(GetOrderParams params) {
    return orderRepository.order(params.orderId);
  }
}

class GetOrderParams {
  const GetOrderParams({required this.orderId});

  final String orderId;
}
