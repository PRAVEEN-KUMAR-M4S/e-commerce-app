import 'package:grocery_app/core/error/exceptions.dart';
import 'package:grocery_app/core/network/post_request.dart';
import 'package:grocery_app/features/payment/models/payment_status_model.dart';
import 'package:grocery_app/features/payment/models/payments_model.dart';
import 'package:grocery_app/features/shop/services/shop_service.dart';
import 'package:grocery_app/utils/constants/api_constants.dart';

/// Talks to the backend payment endpoints.
/// The access token is added by AuthInterceptor.
class PaymentService {
  /// POST /orders/{orderId}/payment — the server makes the Razorpay order.
  Future<PaymentsModel> createPayment(String orderId) async {
    final json = await _call(
      () => postRequest(url: EApiConstants.orderPayment(orderId)),
    );
    return PaymentsModel.fromMap(json as Map<String, dynamic>);
  }

  /// POST /orders/{orderId}/payment/verify — the server checks the signature.
  Future<PaymentStatusModel> verifyPayment(
    String orderId, {
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final json = await _call(
      () => postRequest(
        url: EApiConstants.orderPaymentVerify(orderId),
        body: {
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
      ),
    );
    return PaymentStatusModel.fromMap(json as Map<String, dynamic>);
  }

  /// Runs one request and turns its error into [ShopException].
  Future<dynamic> _call(Future<dynamic> Function() request) async {
    try {
      return await request();
    } on ServerException catch (error) {
      throw ShopException(error.message, statusCode: error.statusCode);
    } on NetworkException catch (error) {
      throw ShopException(error.message);
    }
  }
}
