import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/entities/product.dart';
import 'package:grocery_app/features/shop/domain/repository/shop_repository.dart';

class GetProductsUsecase
    implements UseCase<EAppProductPage, GetProductsParams> {
  final ShopRepository shopRepository;

  GetProductsUsecase(this.shopRepository);

  @override
  Future<Either<Failure, EAppProductPage>> call(GetProductsParams params) {
    return shopRepository.products(
      query: params.query,
      category: params.category,
      sort: params.sort,
      page: params.page,
      pageSize: params.pageSize,
    );
  }
}

class GetProductsParams {
  const GetProductsParams({
    this.query = '',
    this.category,
    this.sort = 'newest',
    this.page = 1,
    this.pageSize = 50,
  });

  final String query;
  final String? category;
  final String sort;
  final int page;
  final int pageSize;
}
