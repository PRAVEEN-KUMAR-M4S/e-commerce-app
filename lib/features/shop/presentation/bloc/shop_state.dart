import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/shop/domain/entities/cart.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';
import 'package:grocery_app/features/shop/domain/entities/product.dart';

// --- Products ---

/// The product list and the filters on the device.
class ProductState extends Equatable {
  const ProductState({
    this.products = const [],
    this.isLoading = false,
    this.errorMessage,
    this.query = '',
    this.category,
    this.sort = 'newest',
  });

  final List<EAppProduct> products;
  final bool isLoading;
  final String? errorMessage;
  final String query;
  final String? category;
  final String sort;

  List<String> get categories {
    final seen = <String>{};
    for (final product in products) {
      if (product.category.isNotEmpty) seen.add(product.category);
    }
    final list = seen.toList()..sort();
    return list;
  }

  /// Products after the search text, the category and the sort choice.
  List<EAppProduct> get filtered {
    final text = query.trim().toLowerCase();
    final only = category;

    final list = products.where((product) {
      final matchesText = text.isEmpty ||
          product.name.toLowerCase().contains(text) ||
          product.category.toLowerCase().contains(text);
      final matchesCategory = only == null || product.category == only;
      return matchesText && matchesCategory;
    }).toList();

    switch (sort) {
      case 'price_asc':
        list.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
      case 'price_desc':
        list.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
      case 'name':
        list.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      default:
        break;
    }
    return list;
  }

  ProductState copyWith({
    List<EAppProduct>? products,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? query,
    String? category,
    bool clearCategory = false,
    String? sort,
  }) {
    return ProductState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      sort: sort ?? this.sort,
    );
  }

  @override
  List<Object?> get props => [
        products,
        isLoading,
        errorMessage,
        query,
        category,
        sort,
      ];
}

// --- Cart ---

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

// --- Orders ---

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
      placedOrder: clearPlacedOrder ? null : (placedOrder ?? this.placedOrder),
      loadedOrder: clearLoadedOrder ? null : (loadedOrder ?? this.loadedOrder),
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

// --- Shop ---

/// The shop data for the whole app: products, cart and orders.
class ShopState extends Equatable {
  const ShopState({
    this.product = const ProductState(),
    this.cart = const CartState(),
    this.orders = const OrderState(),
  });

  final ProductState product;
  final CartState cart;
  final OrderState orders;

  ShopState copyWith({
    ProductState? product,
    CartState? cart,
    OrderState? orders,
  }) {
    return ShopState(
      product: product ?? this.product,
      cart: cart ?? this.cart,
      orders: orders ?? this.orders,
    );
  }

  @override
  List<Object?> get props => [product, cart, orders];
}
