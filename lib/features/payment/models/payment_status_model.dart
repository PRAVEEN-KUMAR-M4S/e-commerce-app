class PaymentStatusModel {
  final String paymentStatus;
  final String orderStatus;
  final String? razorpayPaymentId;
  PaymentStatusModel({
    required this.paymentStatus,
    required this.orderStatus,
    this.razorpayPaymentId,
  });

  PaymentStatusModel copyWith({
    String? paymentStatus,
    String? orderStatus,
    String? razorpayPaymentId,
  }) {
    return PaymentStatusModel(
      paymentStatus: paymentStatus ?? this.paymentStatus,
      orderStatus: orderStatus ?? this.orderStatus,
      razorpayPaymentId: razorpayPaymentId ?? this.razorpayPaymentId,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'paymentStatus': paymentStatus,
      'orderStatus': orderStatus,
      'razorpayPaymentId': razorpayPaymentId,
    };
  }

  bool get isOrderPaid => orderStatus == 'paid';

  factory PaymentStatusModel.fromMap(Map<String, dynamic> map) {
    return PaymentStatusModel(
      paymentStatus: map['paymentStatus'] as String,
      orderStatus: map['orderStatus'] as String,
      razorpayPaymentId: map['razorpayPaymentId'] != null
          ? map['razorpayPaymentId'] as String
          : null,
    );
  }
}
