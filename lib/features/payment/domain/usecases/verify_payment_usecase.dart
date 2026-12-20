import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/payment/domain/entities/payment.dart';
import 'package:grocery_app/features/payment/domain/repository/payment_repository.dart';

class VerifyPaymentUsecase
    implements UseCase<EAppPaymentStatus, VerifyPaymentParams> {
  final PaymentRepository paymentRepository;

  VerifyPaymentUsecase(this.paymentRepository);

  @override
  Future<Either<Failure, EAppPaymentStatus>> call(VerifyPaymentParams params) {
    return paymentRepository.verifyPayment(
      orderId: params.orderId,
      razorpayOrderId: params.razorpayOrderId,
      razorpayPaymentId: params.razorpayPaymentId,
      razorpaySignature: params.razorpaySignature,
    );
  }
}

class VerifyPaymentParams {
  const VerifyPaymentParams({
    required this.orderId,
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.razorpaySignature,
  });

  final String orderId;
  final String razorpayOrderId;
  final String razorpayPaymentId;
  final String razorpaySignature;
}
