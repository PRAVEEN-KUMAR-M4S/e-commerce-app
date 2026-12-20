import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:grocery_app/core/storage/session_storage.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_order_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/get_orders_usecase.dart';
import 'package:grocery_app/features/shop/domain/usecases/place_order_usecase.dart';
import 'package:grocery_app/features/shop/presentation/bloc/order_event.dart';
import 'package:grocery_app/features/shop/presentation/bloc/order_state.dart';

/// Places orders and loads the order history of the signed-in user.
class OrderBloc extends Bloc<OrderEvent, OrderState> {
  OrderBloc({
    required PlaceOrderUsecase placeOrder,
    required GetOrdersUsecase getOrders,
    required GetOrderUsecase getOrder,
    required SessionStorage storage,
  })  : _placeOrder = placeOrder,
        _getOrders = getOrders,
        _getOrder = getOrder,
        _storage = storage,
        super(const OrderState()) {
    on<OrderPlaceRequested>(_onPlaceRequested);
    on<OrdersLoadRequested>(_onOrdersLoadRequested);
    on<OrderLoadRequested>(_onOrderLoadRequested);
  }

  final PlaceOrderUsecase _placeOrder;
  final GetOrdersUsecase _getOrders;
  final GetOrderUsecase _getOrder;
  final SessionStorage _storage;

  String? get _token => _storage.accessToken;

  Future<void> _onPlaceRequested(
    OrderPlaceRequested event,
    Emitter<OrderState> emit,
  ) async {
    emit(
      state.copyWith(
        isPlacing: true,
        clearError: true,
        clearPlacedOrder: true,
      ),
    );
    if (_token == null) {
      emit(
        state.copyWith(
          isPlacing: false,
          errorMessage: 'Please sign in again.',
        ),
      );
      return;
    }

    final result = await _placeOrder(
      PlaceOrderParams(delivery: event.delivery),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(isPlacing: false, errorMessage: failure.message),
      ),
      (order) => emit(
        state.copyWith(
          isPlacing: false,
          placedOrder: order,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onOrdersLoadRequested(
    OrdersLoadRequested event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    if (_token == null) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Please sign in again.',
        ),
      );
      return;
    }

    final result = await _getOrders(const GetOrdersParams(pageSize: 50));
    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, errorMessage: failure.message),
      ),
      (page) => emit(
        state.copyWith(
          isLoading: false,
          orders: page.items,
          clearError: true,
        ),
      ),
    );
  }

  Future<void> _onOrderLoadRequested(
    OrderLoadRequested event,
    Emitter<OrderState> emit,
  ) async {
    emit(state.copyWith(clearError: true, clearLoadedOrder: true));
    if (_token == null) {
      emit(state.copyWith(errorMessage: 'Please sign in again.'));
      return;
    }

    final result = await _getOrder(GetOrderParams(orderId: event.orderId));
    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (order) => emit(
        state.copyWith(loadedOrder: order, clearError: true),
      ),
    );
  }
}
