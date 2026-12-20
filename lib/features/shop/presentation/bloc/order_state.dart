import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';

/// The order history, the place-order action and one loaded order.
class OrderState extends Equatable {
  const OrderState({
    this.orders = const [],
    this.isLoading = false,
    this.isPlacing = false,
    this.errorMessage,
    this.placedOrder,
    this.loadedOrder,
  });

  final List<EAppOrder> orders;
  final bool isLoading;
  final bool isPlacing;
  final String? errorMessage;
  final EAppOrder? placedOrder;
  final EAppOrder? loadedOrder;

  OrderState copyWith({
    List<EAppOrder>? orders,
    bool? isLoading,
    bool? isPlacing,
    String? errorMessage,
    bool clearError = false,
    EAppOrder? placedOrder,
    bool clearPlacedOrder = false,
    EAppOrder? loadedOrder,
    bool clearLoadedOrder = false,
  }) {
    return OrderState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      isPlacing: isPlacing ?? this.isPlacing,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      placedOrder:
          clearPlacedOrder ? null : (placedOrder ?? this.placedOrder),
      loadedOrder:
          clearLoadedOrder ? null : (loadedOrder ?? this.loadedOrder),
    );
  }

  @override
  List<Object?> get props => [
        orders,
        isLoading,
        isPlacing,
        errorMessage,
        placedOrder,
        loadedOrder,
      ];
}
