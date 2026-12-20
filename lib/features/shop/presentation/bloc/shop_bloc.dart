import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/entities/cart.dart';
import 'package:grocery_app/features/shop/domain/usecases/add_to_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/clear_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_order_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_orders_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_products_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/place_order_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/remove_from_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/set_cart_quantity_usecase.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_event.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_state.dart';

/// Holds the shop data for the whole app: the product list, the cart and
/// the orders. Search, category and sort run on the device, so the product
/// list stays fast and the server is called once.
class ShopBloc extends Bloc<ShopEvent, ShopState> {
  ShopBloc({
    required GetProductsUsecase getProducts,
    required GetCartUsecase getCart,
    required AddToCartUsecase addItem,
    required SetCartQuantityUsecase setQuantity,
    required RemoveFromCartUsecase removeItem,
    required ClearCartUsecase clearCart,
    required PlaceOrderUsecase placeOrder,
    required GetOrdersUsecase getOrders,
    required GetOrderUsecase getOrder,
    required SessionStorage storage,
  })  : _getProducts = getProducts,
        _getCart = getCart,
        _addItem = addItem,
        _setQuantity = setQuantity,
        _removeItem = removeItem,
        _clearCart = clearCart,
        _placeOrder = placeOrder,
        _getOrders = getOrders,
        _getOrder = getOrder,
        _storage = storage,
        super(const ShopState()) {
    // Products
    on<ProductLoadRequested>(_onProductsLoad);
    on<ProductQueryChanged>(_onQueryChanged);
    on<ProductCategoryChanged>(_onCategoryChanged);
    on<ProductSortChanged>(_onSortChanged);
    // Cart
    on<CartFetchRequested>(_onCartFetch);
    on<CartItemAdded>(_onCartAdd);
    on<CartQuantityChanged>(_onCartQuantityChanged);
    on<CartItemRemoved>(_onCartRemove);
    on<CartCleared>(_onCartClear);
    on<CartResetRequested>(_onCartReset);
    // Orders
    on<OrderPlaceRequested>(_onOrderPlaceRequested);
    on<OrdersLoadRequested>(_onOrdersLoadRequested);
    on<OrderLoadRequested>(_onOrderLoadRequested);
  }

  final GetProductsUsecase _getProducts;
  final GetCartUsecase _getCart;
  final AddToCartUsecase _addItem;
  final SetCartQuantityUsecase _setQuantity;
  final RemoveFromCartUsecase _removeItem;
  final ClearCartUsecase _clearCart;
  final PlaceOrderUsecase _placeOrder;
  final GetOrdersUsecase _getOrders;
  final GetOrderUsecase _getOrder;
  final SessionStorage _storage;

  String? get _token => _storage.accessToken;

  // --- Products ---

  Future<void> _onProductsLoad(
    ProductLoadRequested event,
    Emitter<ShopState> emit,
  ) async {
    emit(
      state.copyWith(
        product: state.product.copyWith(isLoading: true, clearError: true),
      ),
    );

    final result = await _getProducts(const GetProductsParams(pageSize: 100));

    result.fold(
      (failure) => emit(
        state.copyWith(
          product: state.product.copyWith(
            isLoading: false,
            errorMessage: failure.message,
          ),
        ),
      ),
      (page) => emit(
        state.copyWith(
          product: state.product.copyWith(
            isLoading: false,
            products: page.items,
            clearError: true,
          ),
        ),
      ),
    );
  }

  void _onQueryChanged(
    ProductQueryChanged event,
    Emitter<ShopState> emit,
  ) {
    emit(state.copyWith(product: state.product.copyWith(query: event.query)));
  }

  void _onCategoryChanged(
    ProductCategoryChanged event,
    Emitter<ShopState> emit,
  ) {
    emit(
      state.copyWith(
        product: state.product.copyWith(
          category: event.category,
          clearCategory: event.category == null,
        ),
      ),
    );
  }

  void _onSortChanged(
    ProductSortChanged event,
    Emitter<ShopState> emit,
  ) {
    emit(state.copyWith(product: state.product.copyWith(sort: event.sort)));
  }

  // --- Cart ---

  Future<void> _onCartFetch(
    CartFetchRequested event,
    Emitter<ShopState> emit,
  ) async {
    emit(
      state.copyWith(
        cart: state.cart.copyWith(
          isLoading: true,
          clearError: true,
          clearFeedback: true,
        ),
      ),
    );
    if (_token == null) {
      emit(
        state.copyWith(
          cart: state.cart.copyWith(
            isLoading: false,
            errorMessage: 'Please sign in again.',
          ),
        ),
      );
      return;
    }

    final result = await _getCart(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(
          cart: state.cart.copyWith(
            isLoading: false,
            errorMessage: failure.message,
          ),
        ),
      ),
      (cart) => emit(
        state.copyWith(
          cart: state.cart.copyWith(
            isLoading: false,
            cart: cart,
            clearError: true,
          ),
        ),
      ),
    );
  }

  Future<void> _onCartAdd(CartItemAdded event, Emitter<ShopState> emit) async {
    emit(
      state.copyWith(
        cart: state.cart.copyWith(
          isUpdating: true,
          clearError: true,
          clearFeedback: true,
        ),
      ),
    );
    if (_token == null) {
      emit(
        state.copyWith(
          cart: _cartFailed(event.token, 'Please sign in again.'),
        ),
      );
      return;
    }

    final result = await _addItem(
      AddToCartParams(
        productId: event.productId,
        quantity: event.quantity,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(cart: _cartFailed(event.token, failure.message)),
      ),
      (cart) => emit(state.copyWith(cart: _cartSucceeded(event.token, cart))),
    );
  }

  Future<void> _onCartQuantityChanged(
    CartQuantityChanged event,
    Emitter<ShopState> emit,
  ) async {
    if (event.quantity < 1) {
      await _removeWithToken(event.productId, event.token, emit);
      return;
    }

    emit(
      state.copyWith(
        cart: state.cart.copyWith(
          isUpdating: true,
          clearError: true,
          clearFeedback: true,
        ),
      ),
    );
    if (_token == null) {
      emit(
        state.copyWith(
          cart: _cartFailed(event.token, 'Please sign in again.'),
        ),
      );
      return;
    }

    final result = await _setQuantity(
      SetCartQuantityParams(
        productId: event.productId,
        quantity: event.quantity,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(cart: _cartFailed(event.token, failure.message)),
      ),
      (cart) => emit(state.copyWith(cart: _cartSucceeded(event.token, cart))),
    );
  }

  Future<void> _onCartRemove(
    CartItemRemoved event,
    Emitter<ShopState> emit,
  ) {
    return _removeWithToken(event.productId, event.token, emit);
  }

  Future<void> _removeWithToken(
    String productId,
    Object token,
    Emitter<ShopState> emit,
  ) async {
    emit(
      state.copyWith(
        cart: state.cart.copyWith(
          isUpdating: true,
          clearError: true,
          clearFeedback: true,
        ),
      ),
    );
    if (_token == null) {
      emit(
        state.copyWith(cart: _cartFailed(token, 'Please sign in again.')),
      );
      return;
    }

    final result = await _removeItem(
      RemoveFromCartParams(productId: productId),
    );
    await result.fold<Future<void>>(
      (failure) async => emit(
        state.copyWith(cart: _cartFailed(token, failure.message)),
      ),
      (_) async {
        // The backend returns 204 for a delete, so reload the cart.
        final cartResult = await _getCart(const NoParams());
        cartResult.fold(
          (failure) => emit(
            state.copyWith(cart: _cartFailed(token, failure.message)),
          ),
          (cart) => emit(
            state.copyWith(cart: _cartSucceeded(token, cart)),
          ),
        );
      },
    );
  }

  Future<void> _onCartClear(
    CartCleared event,
    Emitter<ShopState> emit,
  ) async {
    emit(
      state.copyWith(
        cart: state.cart.copyWith(
          isUpdating: true,
          clearError: true,
          clearFeedback: true,
        ),
      ),
    );
    if (_token == null) {
      emit(
        state.copyWith(
          cart: _cartFailed(event.token, 'Please sign in again.'),
        ),
      );
      return;
    }

    final result = await _clearCart(const NoParams());
    await result.fold<Future<void>>(
      (failure) async => emit(
        state.copyWith(cart: _cartFailed(event.token, failure.message)),
      ),
      (_) async {
        final cartResult = await _getCart(const NoParams());
        cartResult.fold(
          (failure) => emit(
            state.copyWith(cart: _cartFailed(event.token, failure.message)),
          ),
          (cart) => emit(
            state.copyWith(cart: _cartSucceeded(event.token, cart)),
          ),
        );
      },
    );
  }

  void _onCartReset(CartResetRequested event, Emitter<ShopState> emit) {
    emit(state.copyWith(cart: const CartState()));
  }

  CartState _cartFailed(Object token, String message) {
    return state.cart.copyWith(
      isUpdating: false,
      errorMessage: message,
      feedback: CartFeedback(
        token: token,
        success: false,
        message: message,
      ),
    );
  }

  CartState _cartSucceeded(Object token, EAppCart cart) {
    return state.cart.copyWith(
      isUpdating: false,
      cart: cart,
      clearError: true,
      feedback: CartFeedback(token: token, success: true),
    );
  }

  // --- Orders ---

  Future<void> _onOrderPlaceRequested(
    OrderPlaceRequested event,
    Emitter<ShopState> emit,
  ) async {
    emit(
      state.copyWith(
        orders: state.orders.copyWith(
          isPlacing: true,
          clearError: true,
          clearPlacedOrder: true,
        ),
      ),
    );
    if (_token == null) {
      emit(
        state.copyWith(
          orders: state.orders.copyWith(
            isPlacing: false,
            errorMessage: 'Please sign in again.',
          ),
        ),
      );
      return;
    }

    final result = await _placeOrder(
      PlaceOrderParams(delivery: event.delivery),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          orders: state.orders.copyWith(
            isPlacing: false,
            errorMessage: failure.message,
          ),
        ),
      ),
      (order) => emit(
        state.copyWith(
          orders: state.orders.copyWith(
            isPlacing: false,
            placedOrder: order,
            clearError: true,
          ),
        ),
      ),
    );
  }

  Future<void> _onOrdersLoadRequested(
    OrdersLoadRequested event,
    Emitter<ShopState> emit,
  ) async {
    emit(
      state.copyWith(
        orders: state.orders.copyWith(isLoading: true, clearError: true),
      ),
    );
    if (_token == null) {
      emit(
        state.copyWith(
          orders: state.orders.copyWith(
            isLoading: false,
            errorMessage: 'Please sign in again.',
          ),
        ),
      );
      return;
    }

    final result = await _getOrders(const GetOrdersParams(pageSize: 50));
    result.fold(
      (failure) => emit(
        state.copyWith(
          orders: state.orders.copyWith(
            isLoading: false,
            errorMessage: failure.message,
          ),
        ),
      ),
      (page) => emit(
        state.copyWith(
          orders: state.orders.copyWith(
            isLoading: false,
            orders: page.items,
            clearError: true,
          ),
        ),
      ),
    );
  }

  Future<void> _onOrderLoadRequested(
    OrderLoadRequested event,
    Emitter<ShopState> emit,
  ) async {
    emit(
      state.copyWith(
        orders: state.orders.copyWith(
          clearError: true,
          clearLoadedOrder: true,
        ),
      ),
    );
    if (_token == null) {
      emit(
        state.copyWith(
          orders: state.orders.copyWith(
            errorMessage: 'Please sign in again.',
          ),
        ),
      );
      return;
    }

    final result = await _getOrder(GetOrderParams(orderId: event.orderId));
    result.fold(
      (failure) => emit(
        state.copyWith(
          orders: state.orders.copyWith(errorMessage: failure.message),
        ),
      ),
      (order) => emit(
        state.copyWith(
          orders: state.orders.copyWith(
            loadedOrder: order,
            clearError: true,
          ),
        ),
      ),
    );
  }
}
