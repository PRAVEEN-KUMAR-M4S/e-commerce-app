import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/features/payment/domain/entities/payment.dart';

abstract interface class PaymentRepository {
  /// Makes the Razorpay order on the server.
  Future<Either<Failure, EAppPayment>> createPayment(String orderId);

  /// Asks the server to check the signature and mark the order paid.
  Future<Either<Failure, EAppPaymentStatus>> verifyPayment({
    required String orderId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });
}
