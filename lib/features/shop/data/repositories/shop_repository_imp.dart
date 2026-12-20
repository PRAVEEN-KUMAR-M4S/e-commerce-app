import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/exceptions.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/features/shop/data/datasource/shop_remote_data_source.dart';
import 'package:grocery_app/features/shop/domain/entities/cart.dart';
import 'package:grocery_app/features/shop/domain/entities/product.dart';
import 'package:grocery_app/features/shop/domain/repository/shop_repository.dart';

/// Joins the shop API calls and the domain. It turns exceptions into Failures,
/// so the domain and the UI never see `ServerException`.
class ShopRepositoryImp implements ShopRepository {
  ShopRepositoryImp({required ShopRemoteDataSource remote}) : _remote = remote;

  final ShopRemoteDataSource _remote;

  @override
  Future<Either<Failure, EAppProductPage>> products({
    String query = '',
    String? category,
    String sort = 'newest',
    int page = 1,
    int pageSize = 50,
  }) {
    return _guard(
      () async => (await _remote.products(
        query: query,
        category: category,
        sort: sort,
        page: page,
        pageSize: pageSize,
      ))
          .toEntity(),
      fallback: 'Could not load products. Please try again.',
    );
  }

  @override
  Future<Either<Failure, EAppCart>> cart() {
    return _guard(
      () async => (await _remote.cart()).toEntity(),
      fallback: 'Could not load your cart.',
    );
  }

  @override
  Future<Either<Failure, EAppCart>> addItem(
    String productId, {
    int quantity = 1,
  }) {
    return _guard(
      () async =>
          (await _remote.addItem(productId, quantity: quantity)).toEntity(),
      fallback: 'Could not add this item to the cart.',
    );
  }

  @override
  Future<Either<Failure, EAppCart>> setQuantity(
    String productId,
    int quantity,
  ) {
    return _guard(
      () async =>
          (await _remote.setQuantity(productId, quantity)).toEntity(),
      fallback: 'Could not change the quantity.',
    );
  }

  @override
  Future<Either<Failure, Unit>> removeItem(String productId) {
    return _guard(
      () async {
        await _remote.removeItem(productId);
        return unit;
      },
      fallback: 'Could not remove this item.',
    );
  }

  @override
  Future<Either<Failure, Unit>> clearCart() {
    return _guard(
      () async {
        await _remote.clearCart();
        return unit;
      },
      fallback: 'Could not empty the cart.',
    );
  }

  /// Runs one call and turns exceptions into Failures.
  Future<Either<Failure, T>> _guard<T>(
    Future<T> Function() call, {
    required String fallback,
  }) async {
    try {
      return Right(await call());
    } on ServerException catch (error) {
      return Left(ServerFailure(error.message, statusCode: error.statusCode));
    } on NetworkException catch (error) {
      return Left(NetworkFailure(error.message));
    } catch (_) {
      return Left(ServerFailure(fallback));
    }
  }
}
