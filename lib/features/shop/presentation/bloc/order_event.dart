import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';

/// What happens to orders.
sealed class OrderEvent extends Equatable {
  const OrderEvent();

  @override
  List<Object?> get props => const [];
}

/// Place a new order from the server cart.
final class OrderPlaceRequested extends OrderEvent {
  const OrderPlaceRequested({required this.delivery});

  final EAppDelivery delivery;

  @override
  List<Object?> get props => [delivery];
}

/// Load or reload the order history.
final class OrdersLoadRequested extends OrderEvent {
  const OrdersLoadRequested();
}

/// Load one fresh order, for example to see a new payment status.
final class OrderLoadRequested extends OrderEvent {
  const OrderLoadRequested({required this.orderId});

  final String orderId;

  @override
  List<Object?> get props => [orderId];
}
