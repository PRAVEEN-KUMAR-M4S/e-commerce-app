import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/core/usecase/usecase.dart';
import 'package:grocery_app/features/shop/domain/entities/cart.dart';
import 'package:grocery_app/features/shop/domain/usecases/add_to_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/clear_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/remove_from_cart_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/set_cart_quantity_usecase.dart';
import 'package:grocery_app/features/shop/presentation/bloc/cart_event.dart';
import 'package:grocery_app/features/shop/presentation/bloc/cart_state.dart';

/// Holds the cart of the signed-in user. The server sets all prices.
class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc({
    required GetCartUsecase getCart,
    required AddToCartUsecase addItem,
    required SetCartQuantityUsecase setQuantity,
    required RemoveFromCartUsecase removeItem,
    required ClearCartUsecase clearCart,
    required SessionStorage storage,
  })  : _getCart = getCart,
        _addItem = addItem,
        _setQuantity = setQuantity,
        _removeItem = removeItem,
        _clearCart = clearCart,
        _storage = storage,
        super(const CartState()) {
    on<CartFetchRequested>(_onFetch);
    on<CartItemAdded>(_onAdd);
    on<CartQuantityChanged>(_onQuantityChanged);
    on<CartItemRemoved>(_onRemove);
    on<CartCleared>(_onClear);
    on<CartResetRequested>(_onReset);
  }

  final GetCartUsecase _getCart;
  final AddToCartUsecase _addItem;
  final SetCartQuantityUsecase _setQuantity;
  final RemoveFromCartUsecase _removeItem;
  final ClearCartUsecase _clearCart;
  final SessionStorage _storage;

  String? get _token => _storage.accessToken;

  Future<void> _onFetch(
    CartFetchRequested event,
    Emitter<CartState> emit,
  ) async {
    emit(
      state.copyWith(isLoading: true, clearError: true, clearFeedback: true),
    );
    if (_token == null) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Please sign in again.',
        ),
      );
      return;
    }

    final result = await _getCart(const NoParams());
    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, errorMessage: failure.message),
      ),
      (cart) => emit(
        state.copyWith(isLoading: false, cart: cart, clearError: true),
      ),
    );
  }

  Future<void> _onAdd(CartItemAdded event, Emitter<CartState> emit) async {
    emit(
      state.copyWith(isUpdating: true, clearError: true, clearFeedback: true),
    );
    if (_token == null) {
      emit(_failed(event.token, 'Please sign in again.'));
      return;
    }

    final result = await _addItem(
      AddToCartParams(
        productId: event.productId,
        quantity: event.quantity,
      ),
    );
    result.fold(
      (failure) => emit(_failed(event.token, failure.message)),
      (cart) => emit(_succeeded(event.token, cart)),
    );
  }

  Future<void> _onQuantityChanged(
    CartQuantityChanged event,
    Emitter<CartState> emit,
  ) async {
    if (event.quantity < 1) {
      await _removeWithToken(event.productId, event.token, emit);
      return;
    }

    emit(
      state.copyWith(isUpdating: true, clearError: true, clearFeedback: true),
    );
    if (_token == null) {
      emit(_failed(event.token, 'Please sign in again.'));
      return;
    }

    final result = await _setQuantity(
      SetCartQuantityParams(
        productId: event.productId,
        quantity: event.quantity,
      ),
    );
    result.fold(
      (failure) => emit(_failed(event.token, failure.message)),
      (cart) => emit(_succeeded(event.token, cart)),
    );
  }

  Future<void> _onRemove(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) {
    return _removeWithToken(event.productId, event.token, emit);
  }

  Future<void> _removeWithToken(
    String productId,
    Object token,
    Emitter<CartState> emit,
  ) async {
    emit(
      state.copyWith(isUpdating: true, clearError: true, clearFeedback: true),
    );
    if (_token == null) {
      emit(_failed(token, 'Please sign in again.'));
      return;
    }

    final result = await _removeItem(
      RemoveFromCartParams(productId: productId),
    );
    await result.fold<Future<void>>(
      (failure) async => emit(_failed(token, failure.message)),
      (_) async {
        // The backend returns 204 for a delete, so reload the cart.
        final cartResult = await _getCart(const NoParams());
        cartResult.fold(
          (failure) => emit(_failed(token, failure.message)),
          (cart) => emit(_succeeded(token, cart)),
        );
      },
    );
  }

  Future<void> _onClear(CartCleared event, Emitter<CartState> emit) async {
    emit(
      state.copyWith(isUpdating: true, clearError: true, clearFeedback: true),
    );
    if (_token == null) {
      emit(_failed(event.token, 'Please sign in again.'));
      return;
    }

    final result = await _clearCart(const NoParams());
    await result.fold<Future<void>>(
      (failure) async => emit(_failed(event.token, failure.message)),
      (_) async {
        final cartResult = await _getCart(const NoParams());
        cartResult.fold(
          (failure) => emit(_failed(event.token, failure.message)),
          (cart) => emit(_succeeded(event.token, cart)),
        );
      },
    );
  }

  void _onReset(CartResetRequested event, Emitter<CartState> emit) {
    emit(const CartState());
  }

  CartState _failed(Object token, String message) {
    return state.copyWith(
      isUpdating: false,
      errorMessage: message,
      feedback: CartFeedback(
        token: token,
        success: false,
        message: message,
      ),
    );
  }

  CartState _succeeded(Object token, EAppCart cart) {
    return state.copyWith(
      isUpdating: false,
      cart: cart,
      clearError: true,
      feedback: CartFeedback(token: token, success: true),
    );
  }
}
