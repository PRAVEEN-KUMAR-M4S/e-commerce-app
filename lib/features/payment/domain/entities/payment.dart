import 'package:equatable/equatable.dart';

/// One payment order from the backend. It opens Razorpay Checkout.
class EAppPayment extends Equatable {
  const EAppPayment({
    required this.orderId,
    required this.paymentId,
    required this.keyId,
    required this.razorpayOrderId,
    required this.amount,
    required this.currency,
    required this.status,
  });

  final String orderId;
  final String paymentId;
  final String keyId;
  final String razorpayOrderId;

  /// Rupees. Razorpay Checkout wants paise, so the bloc multiplies by 100.
  final double amount;
  final String currency;
  final String status;

  @override
  List<Object?> get props => [
        orderId,
        paymentId,
        keyId,
        razorpayOrderId,
        amount,
        currency,
        status,
      ];
}

/// The server answer after it checks the payment signature.
class EAppPaymentStatus extends Equatable {
  const EAppPaymentStatus({
    required this.orderId,
    required this.paymentId,
    required this.paymentStatus,
    required this.orderStatus,
    this.razorpayPaymentId,
  });

  final String orderId;
  final String paymentId;
  final String paymentStatus;
  final String orderStatus;
  final String? razorpayPaymentId;

  bool get isOrderPaid => orderStatus == 'paid';

  @override
  List<Object?> get props => [
        orderId,
        paymentId,
        paymentStatus,
        orderStatus,
        razorpayPaymentId,
      ];
}

/// What the payment of one order did. The order screen shows [message].
class EAppPaymentOutcome extends Equatable {
  const EAppPaymentOutcome({
    required this.orderId,
    required this.paid,
    required this.message,
  });

  final String orderId;
  final bool paid;
  final String message;

  @override
  List<Object?> get props => [orderId, paid, message];
}

/// What the checkout window needs to collect the money.
class EAppCheckoutRequest extends Equatable {
  const EAppCheckoutRequest({
    required this.keyId,
    required this.razorpayOrderId,
    required this.amountPaise,
    required this.currency,
    required this.description,
    required this.contact,
    this.email,
  });

  final String keyId;
  final String razorpayOrderId;
  final int amountPaise;
  final String currency;
  final String description;
  final String contact;
  final String? email;

  @override
  List<Object?> get props => [
        keyId,
        razorpayOrderId,
        amountPaise,
        currency,
        description,
        contact,
        email,
      ];
}

/// The answer from the checkout window on the device.
class EAppCheckoutResult extends Equatable {
  const EAppCheckoutResult.success({
    required this.razorpayOrderId,
    required this.razorpayPaymentId,
    required this.signature,
  })  : message = null,
        cancelled = false;

  const EAppCheckoutResult.failure({
    this.message,
    this.cancelled = false,
  })  : razorpayOrderId = null,
        razorpayPaymentId = null,
        signature = null;

  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String? signature;
  final String? message;
  final bool cancelled;

  bool get isSuccess => signature != null;

  @override
  List<Object?> get props => [
        razorpayOrderId,
        razorpayPaymentId,
        signature,
        message,
        cancelled,
      ];
}
