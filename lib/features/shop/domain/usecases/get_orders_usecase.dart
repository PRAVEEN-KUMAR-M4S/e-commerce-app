import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';
import 'package:grocery_app/features/shop/domain/repository/order_repository.dart';

class GetOrdersUsecase implements UseCase<EAppOrderPage, GetOrdersParams> {
  final OrderRepository orderRepository;

  GetOrdersUsecase(this.orderRepository);

  @override
  Future<Either<Failure, EAppOrderPage>> call(GetOrdersParams params) {
    return orderRepository.orders(
      page: params.page,
      pageSize: params.pageSize,
    );
  }
}

class GetOrdersParams {
  const GetOrdersParams({
    this.page = 1,
    this.pageSize = 20,
  });

  final int page;
  final int pageSize;
}
