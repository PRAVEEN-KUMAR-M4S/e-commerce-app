import 'package:grocery_app/features/payment/domain/entities/payment.dart';

double _toDouble(Object? value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

/// The payment order in the API shape.
class PaymentModel {
  const PaymentModel({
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
  final double amount;
  final String currency;
  final String status;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      orderId: json['order_id'] as String? ?? '',
      paymentId: json['payment_id'] as String? ?? '',
      keyId: json['razorpay_key_id'] as String? ?? '',
      razorpayOrderId: json['razorpay_order_id'] as String? ?? '',
      amount: _toDouble(json['amount']),
      currency: json['currency'] as String? ?? 'INR',
      status: json['status'] as String? ?? 'created',
    );
  }

  EAppPayment toEntity() => EAppPayment(
        orderId: orderId,
        paymentId: paymentId,
        keyId: keyId,
        razorpayOrderId: razorpayOrderId,
        amount: amount,
        currency: currency,
        status: status,
      );
}
