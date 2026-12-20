import 'package:grocery_app/features/payment/domain/entities/payment.dart';

/// The payment check result in the API shape.
class PaymentStatusModel {
  const PaymentStatusModel({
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

  factory PaymentStatusModel.fromJson(Map<String, dynamic> json) {
    return PaymentStatusModel(
      orderId: json['order_id'] as String? ?? '',
      paymentId: json['payment_id'] as String? ?? '',
      paymentStatus: json['payment_status'] as String? ?? '',
      orderStatus: json['order_status'] as String? ?? '',
      razorpayPaymentId: json['razorpay_payment_id'] as String?,
    );
  }

  EAppPaymentStatus toEntity() => EAppPaymentStatus(
        orderId: orderId,
        paymentId: paymentId,
        paymentStatus: paymentStatus,
        orderStatus: orderStatus,
        razorpayPaymentId: razorpayPaymentId,
      );
}
