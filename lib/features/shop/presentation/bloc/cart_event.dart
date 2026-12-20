import 'package:equatable/equatable.dart';

/// What happens to the cart.
sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => const [];
}

/// Load the cart from the server.
final class CartFetchRequested extends CartEvent {
  const CartFetchRequested();
}

/// Add one product to the cart.
final class CartItemAdded extends CartEvent {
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
final class CartQuantityChanged extends CartEvent {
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
final class CartItemRemoved extends CartEvent {
  const CartItemRemoved({required this.productId, required this.token});

  final String productId;
  final Object token;

  @override
  List<Object?> get props => [productId, token];
}

/// Remove every item from the cart.
final class CartCleared extends CartEvent {
  const CartCleared({required this.token});

  final Object token;

  @override
  List<Object?> get props => [token];
}

/// Drop the local cart, for example after a logout.
final class CartResetRequested extends CartEvent {
  const CartResetRequested();
}
