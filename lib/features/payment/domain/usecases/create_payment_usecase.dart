import 'package:fpdart/fpdart.dart';
import 'package:grocery_app/core/error/failures.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/payment/domain/entities/payment.dart';
import 'package:grocery_app/features/payment/domain/repository/payment_repository.dart';

class CreatePaymentUsecase implements UseCase<EAppPayment, CreatePaymentParams> {
  final PaymentRepository paymentRepository;

  CreatePaymentUsecase(this.paymentRepository);

  @override
  Future<Either<Failure, EAppPayment>> call(CreatePaymentParams params) {
    return paymentRepository.createPayment(params.orderId);
  }
}

class CreatePaymentParams {
  const CreatePaymentParams({required this.orderId});

  final String orderId;
}
