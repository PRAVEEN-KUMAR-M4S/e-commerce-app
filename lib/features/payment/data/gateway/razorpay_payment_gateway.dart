import 'package:grocery_app/features/payment/domain/entities/payment.dart';
import 'package:grocery_app/features/payment/domain/gateway/payment_gateway.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

/// Opens Razorpay Checkout and turns its callbacks into one result.
class RazorpayPaymentGateway implements PaymentGateway {
  RazorpayPaymentGateway() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onFailure);
  }

  final Razorpay _razorpay = Razorpay();
  void Function(EAppCheckoutResult result)? _onResult;

  @override
  set onResult(void Function(EAppCheckoutResult result) handler) {
    _onResult = handler;
  }

  @override
  void open(EAppCheckoutRequest request) {
    _razorpay.open({
      'key': request.keyId,
      'order_id': request.razorpayOrderId,
      'amount': request.amountPaise,
      'currency': request.currency,
      'name': 'Grocery App',
      'description': request.description,
      'prefill': {
        'contact': request.contact,
        if (request.email != null) 'email': request.email,
      },
      // Turn UPI on for Checkout. Without this, some accounts show cards
      // and netbanking only.
      'method': {
        'upi': true,
        'card': true,
        'netbanking': true,
        'wallet': true,
      },
      'theme': {'color': '#2E7D32'},
    });
  }

  void _onSuccess(PaymentSuccessResponse response) {
    final orderId = response.orderId;
    final paymentId = response.paymentId;
    final signature = response.signature;

    if (orderId == null ||
        paymentId == null ||
        signature == null ||
        signature.isEmpty) {
      _onResult?.call(
        const EAppCheckoutResult.failure(
          message: 'The payment result is incomplete.',
        ),
      );
      return;
    }

    _onResult?.call(
      EAppCheckoutResult.success(
        razorpayOrderId: orderId,
        razorpayPaymentId: paymentId,
        signature: signature,
      ),
    );
  }

  void _onFailure(PaymentFailureResponse response) {
    // Code 2 means the customer closed Checkout.
    final cancelled = response.code == Razorpay.PAYMENT_CANCELLED;
    _onResult?.call(
      EAppCheckoutResult.failure(
        message: cancelled
            ? 'Payment cancelled.'
            : response.message ?? 'The payment did not complete.',
        cancelled: cancelled,
      ),
    );
  }

  @override
  void dispose() {
    _onResult = null;
    _razorpay.clear();
  }
}
