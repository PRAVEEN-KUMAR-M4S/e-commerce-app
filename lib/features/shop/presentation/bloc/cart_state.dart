import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/shop/domain/entities/cart.dart';

/// The result of one cart action. The screen shows [message] on failure.
class CartFeedback extends Equatable {
  const CartFeedback({
    required this.token,
    required this.success,
    this.message,
  });

  final Object token;
  final bool success;
  final String? message;

  @override
  List<Object?> get props => [token, success, message];
}

/// The cart of the signed-in user and the state of the last request.
class CartState extends Equatable {
  const CartState({
    this.cart,
    this.isLoading = false,
    this.isUpdating = false,
    this.errorMessage,
    this.feedback,
  });

  final EAppCart? cart;
  final bool isLoading;
  final bool isUpdating;
  final String? errorMessage;
  final CartFeedback? feedback;

  int get itemCount => cart?.totalQuantity ?? 0;

  bool get isEmpty => cart?.items.isEmpty ?? true;

  CartState copyWith({
    EAppCart? cart,
    bool clearCart = false,
    bool? isLoading,
    bool? isUpdating,
    String? errorMessage,
    bool clearError = false,
    CartFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return CartState(
      cart: clearCart ? null : (cart ?? this.cart),
      isLoading: isLoading ?? this.isLoading,
      isUpdating: isUpdating ?? this.isUpdating,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
    );
  }

  @override
  List<Object?> get props => [
        cart,
        isLoading,
        isUpdating,
        errorMessage,
        feedback,
      ];
}
