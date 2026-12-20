import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/exceptions.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/features/shop/data/datasource/order_remote_data_source.dart';
import 'package:grocery_app/features/shop/data/model/order_model.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';
import 'package:grocery_app/features/shop/domain/repository/order_repository.dart';

/// Joins the order API calls and the domain. It turns exceptions into Failures,
/// so the domain and the UI never see `ServerException`.
class OrderRepositoryImp implements OrderRepository {
  OrderRepositoryImp({required OrderRemoteDataSource remote})
      : _remote = remote;

  final OrderRemoteDataSource _remote;

  @override
  Future<Either<Failure, EAppOrder>> placeOrder(EAppDelivery delivery) {
    return _guard(
      () async => (await _remote.createOrder(
        DeliveryModel.fromEntity(delivery),
      ))
          .toEntity(),
      fallback: 'Could not place the order. Please try again.',
    );
  }

  @override
  Future<Either<Failure, EAppOrderPage>> orders({
    int page = 1,
    int pageSize = 20,
  }) {
    return _guard(
      () async =>
          (await _remote.orders(page: page, pageSize: pageSize)).toEntity(),
      fallback: 'Could not load your orders.',
    );
  }

  @override
  Future<Either<Failure, EAppOrder>> order(String orderId) {
    return _guard(
      () async => (await _remote.order(orderId)).toEntity(),
      fallback: 'Could not load this order.',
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
