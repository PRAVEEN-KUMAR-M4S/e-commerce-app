import 'package:grocery_app/features/payment/domain/entities/payment.dart';

/// The checkout window on the device (Razorpay).
/// The bloc opens it and gets one result for each payment try.
abstract interface class PaymentGateway {
  /// Sets the one handler for every result. Call it one time.
  set onResult(void Function(EAppCheckoutResult result) handler);

  void open(EAppCheckoutRequest request);

  void dispose();
}
