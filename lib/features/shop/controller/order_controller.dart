import 'package:get/get.dart';
import 'package:grocery_app/core/di/init_dependencies.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';

import '../models/order_model.dart';
import '../services/order_service.dart';
import '../services/shop_service.dart';

/// Places orders and loads the order history of the signed-in user.
class OrderController extends GetxController {
  OrderController({OrderService? service})
      : _service = service ?? OrderService();

  final OrderService _service;

  final RxList<EAppOrder> orders = <EAppOrder>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isPlacing = false.obs;
  final RxnString errorMessage = RxnString();

  String? get _token => serviceLocator<AuthBloc>().state.accessToken;

  /// Returns the new order, or null on failure. Read [errorMessage] on null.
  Future<EAppOrder?> placeOrder(EAppDelivery delivery) async {
    if (_token == null) {
      errorMessage.value = 'Please sign in again.';
      return null;
    }

    isPlacing.value = true;
    errorMessage.value = null;
    try {
      return await _service.createOrder(delivery);
    } on ShopException catch (error) {
      errorMessage.value = error.message;
      return null;
    } catch (_) {
      errorMessage.value = 'Could not place the order. Please try again.';
      return null;
    } finally {
      isPlacing.value = false;
    }
  }

  Future<void> loadOrders() async {
    if (_token == null) return;

    isLoading.value = true;
    errorMessage.value = null;
    try {
      final page = await _service.orders(pageSize: 50);
      orders.assignAll(page.items);
    } on ShopException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Could not load your orders.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Loads one fresh order, for example to see a new payment status.
  Future<EAppOrder?> loadOrder(String orderId) async {
    if (_token == null) return null;

    try {
      return await _service.order(orderId);
    } on ShopException catch (error) {
      errorMessage.value = error.message;
      return null;
    } catch (_) {
      errorMessage.value = 'Could not load this order.';
      return null;
    }
  }
}
