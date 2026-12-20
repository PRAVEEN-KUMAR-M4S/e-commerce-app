import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/features/payment/domain/entities/payment.dart';
import 'package:grocery_app/features/payment/domain/gateway/payment_gateway.dart';
import 'package:grocery_app/features/payment/domain/usecases/create_payment_usecase.dart';
import 'package:grocery_app/features/payment/domain/usecases/verify_payment_usecase.dart';
import 'package:grocery_app/features/payment/presentation/bloc/payment_event.dart';
import 'package:grocery_app/features/payment/presentation/bloc/payment_state.dart';

/// Starts a payment, opens Razorpay Checkout and checks the result with the
/// server.
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc({
    required CreatePaymentUsecase createPayment,
    required VerifyPaymentUsecase verifyPayment,
    required PaymentGateway gateway,
    required SessionStorage storage,
  })  : _createPayment = createPayment,
        _verifyPayment = verifyPayment,
        _gateway = gateway,
        _storage = storage,
        super(const PaymentState()) {
    _gateway.onResult =
        (result) => add(PaymentCheckoutFinished(result: result));
    on<PaymentPayRequested>(_onPayRequested);
    on<PaymentCheckoutFinished>(_onCheckoutFinished);
  }

  final CreatePaymentUsecase _createPayment;
  final VerifyPaymentUsecase _verifyPayment;
  final PaymentGateway _gateway;
  final SessionStorage _storage;

  /// The order the current payment belongs to.
  String? _orderId;

  Future<void> _onPayRequested(
    PaymentPayRequested event,
    Emitter<PaymentState> emit,
  ) async {
    if (state.isBusy) return;

    if (_storage.accessToken == null) {
      emit(
        state.copyWith(
          outcome: EAppPaymentOutcome(
            orderId: event.order.id,
            paid: false,
            message: 'Please sign in again.',
          ),
        ),
      );
      return;
    }

    emit(state.copyWith(isBusy: true, clearOutcome: true));
    _orderId = event.order.id;

    final result = await _createPayment(
      CreatePaymentParams(orderId: event.order.id),
    );
    result.fold(
      (failure) => _finish(paid: false, message: failure.message, emit: emit),
      (payment) {
        _gateway.open(
          EAppCheckoutRequest(
            keyId: payment.keyId,
            razorpayOrderId: payment.razorpayOrderId,
            amountPaise: (payment.amount * 100).round(),
            currency: payment.currency,
            description:
                'Order #${event.order.id.split('-').first.toUpperCase()}',
            contact: event.order.delivery.phone,
            email: event.email,
          ),
        );
      },
    );
  }

  Future<void> _onCheckoutFinished(
    PaymentCheckoutFinished event,
    Emitter<PaymentState> emit,
  ) async {
    if (_orderId == null) return;

    final result = event.result;
    if (!result.isSuccess) {
      _finish(
        paid: false,
        message: result.message ?? 'The payment did not complete.',
        emit: emit,
      );
      return;
    }

    if (_storage.accessToken == null) {
      _finish(paid: false, message: 'Please sign in again.', emit: emit);
      return;
    }

    final verified = await _verifyPayment(
      VerifyPaymentParams(
        orderId: _orderId!,
        razorpayOrderId: result.razorpayOrderId!,
        razorpayPaymentId: result.razorpayPaymentId!,
        razorpaySignature: result.signature!,
      ),
    );
    verified.fold(
      (failure) => _finish(
        paid: false,
        message: failure.message,
        emit: emit,
      ),
      (status) => _finish(
        paid: status.isOrderPaid,
        message: status.isOrderPaid
            ? 'Payment successful. Your order is paid.'
            : 'The server did not confirm the payment.',
        emit: emit,
      ),
    );
  }

  void _finish({
    required bool paid,
    required String message,
    required Emitter<PaymentState> emit,
  }) {
    final orderId = _orderId ?? '';
    _orderId = null;
    emit(
      state.copyWith(
        isBusy: false,
        outcome: EAppPaymentOutcome(
          orderId: orderId,
          paid: paid,
          message: message,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    _gateway.dispose();
    return super.close();
  }
}
