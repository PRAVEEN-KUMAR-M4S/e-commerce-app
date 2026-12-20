import 'package:grocery_app/core/network/post_request.dart';
import 'package:grocery_app/features/payment/data/model/payment_model.dart';
import 'package:grocery_app/features/payment/data/model/payment_status_model.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';

/// The raw API calls of the payment feature: `/orders/{orderId}/payment`.
/// The access token is added by AuthInterceptor.
abstract interface class PaymentRemoteDataSource {
  /// POST /orders/{orderId}/payment — the server makes the Razorpay order.
  Future<PaymentModel> createPayment(String orderId);

  /// POST /orders/{orderId}/payment/verify — the server checks the signature.
  Future<PaymentStatusModel> verifyPayment(
    String orderId, {
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  });
}

class PaymentRemoteDataSourceImpl implements PaymentRemoteDataSource {
  @override
  Future<PaymentModel> createPayment(String orderId) async {
    final json = await postRequest(url: EApiConstants.orderPayment(orderId));
    return PaymentModel.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<PaymentStatusModel> verifyPayment(
    String orderId, {
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final json = await postRequest(
      url: EApiConstants.orderPaymentVerify(orderId),
      body: {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      },
    );
    return PaymentStatusModel.fromJson(json as Map<String, dynamic>);
  }
}
