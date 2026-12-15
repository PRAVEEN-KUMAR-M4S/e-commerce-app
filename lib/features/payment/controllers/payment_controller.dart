import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/di/init_dependencies.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grocery_app/features/payment/services/payment_service.dart';
import 'package:grocery_app/features/shop/models/order_model.dart';
import 'package:grocery_app/features/shop/services/shop_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class EAppPaymentOutcome {
  const EAppPaymentOutcome({
    required this.orderId,
    required this.paid,
    required this.message,
  });

  final String orderId;
  final bool paid;
  final String message;
}

class PaymentController extends GetxController {
  final PaymentService _service;

  PaymentController({PaymentService? service})
      : _service = service ?? PaymentService();

  final Razorpay _razorpay = Razorpay();

  /// True from the first request until the server answers again.
  final RxBool isBusy = false.obs;

  /// New value after every attempt. The screen listens with ever().
  final Rxn<EAppPaymentOutcome> outcome = Rxn<EAppPaymentOutcome>();

  /// The order the current Checkout belongs to.
  String? _orderId;

  @override
  void onInit() {
    super.onInit();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onFailure);
  }

  @override
  void onClose() {
    _razorpay.clear();
    super.onClose();
  }

  Future<void> pay(EAppOrder order) async {
    if (isBusy.value) return;

    final token = serviceLocator<AuthBloc>().state.accessToken;
    if (token == null) {
      outcome.value = EAppPaymentOutcome(
        orderId: order.id,
        paid: false,
        message: 'Please sign in again.',
      );
      return;
    }

    isBusy.value = true;
    outcome.value = null;
    _orderId = order.id;

    try {
      final payment = await _service.createPayment(order.id);
      final user = serviceLocator<AuthBloc>().state.user;

      _razorpay.open({
        'key': payment.keyId,
        'order_id': payment.razorpayOrderId,
        'amount': (payment.amount * 100).round(), // rupees -> paise
        'currency': payment.currency,
        'name': 'Grocery App',
        'description': 'Order #${order.id.split('-').first.toUpperCase()}',
        'prefill': {
          'contact': order.delivery.phone,
          if (user?.email != null) 'email': user!.email,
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
    } on ShopException catch (error) {
      _finish(paid: false, message: error.message);
    } catch (e, st) {
      debugPrint('Payment error: $e');
      debugPrintStack(stackTrace: st);
      _finish(paid: false, message: 'Could not start the payment.');
    }
  }

  Future<void> _onSuccess(PaymentSuccessResponse response) async {
    final orderId = _orderId;
    final token = serviceLocator<AuthBloc>().state.accessToken;
    final signature = response.signature;

    if (orderId == null) return;
    if (token == null ||
        signature == null ||
        signature.isEmpty ||
        response.orderId == null ||
        response.paymentId == null) {
      _finish(paid: false, message: 'The payment result is incomplete.');
      return;
    }

    try {
      final status = await _service.verifyPayment(
        orderId,
        razorpayOrderId: response.orderId!,
        razorpayPaymentId: response.paymentId!,
        razorpaySignature: signature,
      );
      _finish(
        paid: status.isOrderPaid,
        message: status.isOrderPaid
            ? 'Payment successful. Your order is paid.'
            : 'The server did not confirm the payment.',
      );
    } on ShopException catch (error) {
      _finish(paid: false, message: error.message);
    } catch (_) {
      _finish(paid: false, message: 'Could not check the payment.');
    }
  }

  void _onFailure(PaymentFailureResponse response) {
    if (_orderId == null) return;
    // Code 2 means the customer closed Checkout.
    final message = response.code == Razorpay.PAYMENT_CANCELLED
        ? 'Payment cancelled.'
        : response.message ?? 'The payment did not complete.';
    _finish(paid: false, message: message);
  }

  void _finish({required bool paid, required String message}) {
    outcome.value = EAppPaymentOutcome(
      orderId: _orderId ?? '',
      paid: paid,
      message: message,
    );
    isBusy.value = false;
  }
}
