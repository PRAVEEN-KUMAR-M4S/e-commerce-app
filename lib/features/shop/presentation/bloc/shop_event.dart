import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';

/// What happens in the shop: products, cart and orders.
sealed class ShopEvent extends Equatable {
  const ShopEvent();

  @override
  List<Object?> get props => const [];
}

// --- Products ---

/// Load or reload the product list from the server.
final class ProductLoadRequested extends ShopEvent {
  const ProductLoadRequested();
}

/// The search text changed.
final class ProductQueryChanged extends ShopEvent {
  const ProductQueryChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// The user picked a category. Null means "All".
final class ProductCategoryChanged extends ShopEvent {
  const ProductCategoryChanged(this.category);

  final String? category;

  @override
  List<Object?> get props => [category];
}

/// The user picked a sort order.
final class ProductSortChanged extends ShopEvent {
  const ProductSortChanged(this.sort);

  final String sort;

  @override
  List<Object?> get props => [sort];
}

// --- Cart ---

/// Load the cart from the server.
final class CartFetchRequested extends ShopEvent {
  const CartFetchRequested();
}

/// Add one product to the cart.
final class CartItemAdded extends ShopEvent {
  const CartItemAdded({
    required this.productId,
    this.quantity = 1,
    required this.token,
  });

  final String productId;
  final int quantity;

  /// Tells the screen which action a result belongs to.
  final Object token;

  @override
  List<Object?> get props => [productId, quantity, token];
}

/// Set the quantity of one cart item. A quantity below 1 removes the item.
final class CartQuantityChanged extends ShopEvent {
  const CartQuantityChanged({
    required this.productId,
    required this.quantity,
    required this.token,
  });

  final String productId;
  final int quantity;
  final Object token;

  @override
  List<Object?> get props => [productId, quantity, token];
}

/// Remove one item from the cart.
final class CartItemRemoved extends ShopEvent {
  const CartItemRemoved({required this.productId, required this.token});

  final String productId;
  final Object token;

  @override
  List<Object?> get props => [productId, token];
}

/// Remove every item from the cart.
final class CartCleared extends ShopEvent {
  const CartCleared({required this.token});

  final Object token;

  @override
  List<Object?> get props => [token];
}

/// Drop the local cart, for example after a logout.
final class CartResetRequested extends ShopEvent {
  const CartResetRequested();
}

// --- Orders ---

/// Place a new order from the server cart.
final class OrderPlaceRequested extends ShopEvent {
  const OrderPlaceRequested({required this.delivery});

  final EAppDelivery delivery;

  @override
  List<Object?> get props => [delivery];
}

/// Load or reload the order history.
final class OrdersLoadRequested extends ShopEvent {
  const OrdersLoadRequested();
}

/// Load one fresh order, for example to see a new payment status.
final class OrderLoadRequested extends ShopEvent {
  const OrderLoadRequested({required this.orderId});

  final String orderId;

  @override
  List<Object?> get props => [orderId];
}
