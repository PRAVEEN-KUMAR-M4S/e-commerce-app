import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/exceptions.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/features/payment/data/datasource/payment_remote_data_source.dart';
import 'package:grocery_app/features/payment/domain/entities/payment.dart';
import 'package:grocery_app/features/payment/domain/repository/payment_repository.dart';

/// Joins the payment API calls and the domain. It turns exceptions into
/// Failures, so the domain and the UI never see `ServerException`.
class PaymentRepositoryImp implements PaymentRepository {
  PaymentRepositoryImp({required PaymentRemoteDataSource remote})
      : _remote = remote;

  final PaymentRemoteDataSource _remote;

  @override
  Future<Either<Failure, EAppPayment>> createPayment(String orderId) {
    return _guard(
      () async => (await _remote.createPayment(orderId)).toEntity(),
      fallback: 'Could not start the payment.',
    );
  }

  @override
  Future<Either<Failure, EAppPaymentStatus>> verifyPayment({
    required String orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) {
    return _guard(
      () async => (await _remote.verifyPayment(
        orderId,
        razorpayOrderId: razorpayOrderId,
        razorpayPaymentId: razorpayPaymentId,
        razorpaySignature: razorpaySignature,
      ))
          .toEntity(),
      fallback: 'Could not check the payment.',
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
