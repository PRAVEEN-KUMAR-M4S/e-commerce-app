class PaymentsModel {
  final String orderId;
  final String paymentId;
  final String keyId;
  final String razorpayOrderId;

  /// Rupees. Razorpay Checkout wants paise, so multiply by 100 before open().
  final double amount;
  final String currency;
  final String status;
  PaymentsModel({
    required this.orderId,
    required this.paymentId,
    required this.keyId,
    required this.razorpayOrderId,
    required this.amount,
    required this.currency,
    required this.status,
  });

  PaymentsModel copyWith({
    String? orderId,
    String? paymentId,
    String? keyId,
    String? razorpayOrderId,
    double? amount,
    String? currency,
    String? status,
  }) {
    return PaymentsModel(
      orderId: orderId ?? this.orderId,
      paymentId: paymentId ?? this.paymentId,
      keyId: keyId ?? this.keyId,
      razorpayOrderId: razorpayOrderId ?? this.razorpayOrderId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'orderId': orderId,
      'paymentId': paymentId,
      'keyId': keyId,
      'razorpayOrderId': razorpayOrderId,
      'amount': amount,
      'currency': currency,
      'status': status,
    };
  }

  factory PaymentsModel.fromMap(Map<String, dynamic> map) {
    return PaymentsModel(
      orderId: map['order_id'] as String,
      paymentId: map['payment_id'] as String,
      keyId: map['razorpay_key_id'] as String,
      razorpayOrderId: map['razorpay_order_id'] as String,
      amount: map['amount'] as double,
      currency: map['currency'] as String,
      status: map['status'] as String,
    );
  }
}
