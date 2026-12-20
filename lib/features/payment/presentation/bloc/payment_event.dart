import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/payment/domain/entities/payment.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';

/// What happens to a payment.
sealed class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => const [];
}

/// Pay one pending order.
final class PaymentPayRequested extends PaymentEvent {
  const PaymentPayRequested({required this.order, this.email});

  final EAppOrder order;
  final String? email;

  @override
  List<Object?> get props => [order, email];
}

/// The checkout window answered. The payment gateway sends this event.
final class PaymentCheckoutFinished extends PaymentEvent {
  const PaymentCheckoutFinished({required this.result});

  final EAppCheckoutResult result;

  @override
  List<Object?> get props => [result];
}
