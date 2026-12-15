import 'package:get/get.dart';
import 'package:grocery_app/core/di/init_dependencies.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';

import '../models/cart_model.dart';
import '../services/shop_service.dart';

/// Holds the cart of the signed-in user. The server sets all prices.
class CartController extends GetxController {
  CartController({ShopService? service}) : _service = service ?? ShopService();

  final ShopService _service;

  final Rxn<EAppCart> cart = Rxn<EAppCart>();
  final RxBool isLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxnString errorMessage = RxnString();

  int get itemCount => cart.value?.totalQuantity ?? 0;

  bool get isEmpty => cart.value?.items.isEmpty ?? true;

  String? get _token => serviceLocator<AuthBloc>().state.accessToken;

  Future<void> fetch() async {
    final token = _token;
    if (token == null) return;

    isLoading.value = true;
    errorMessage.value = null;
    try {
      cart.value = await _service.cart();
    } on ShopException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Could not load your cart.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> add(String productId, {int quantity = 1}) {
    return _send(
      () => _service.addItem(productId, quantity: quantity),
      'Could not add this item to the cart.',
    );
  }

  Future<bool> setQuantity(String productId, int quantity) {
    if (quantity < 1) return remove(productId);
    return _send(
      () => _service.setQuantity(productId, quantity),
      'Could not change the quantity.',
    );
  }

  Future<bool> remove(String productId) async {
    if (_token == null) return false;

    isUpdating.value = true;
    errorMessage.value = null;
    try {
      await _service.removeItem(productId);
      await fetch();
      return true;
    } on ShopException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = 'Could not remove this item.';
      return false;
    } finally {
      isUpdating.value = false;
    }
  }

  Future<void> clear() async {
    if (_token == null) return;

    isUpdating.value = true;
    errorMessage.value = null;
    try {
      await _service.clearCart();
      await fetch();
    } on ShopException catch (error) {
      errorMessage.value = error.message;
    } catch (_) {
      errorMessage.value = 'Could not empty the cart.';
    } finally {
      isUpdating.value = false;
    }
  }

  /// Drops the local copy, for example after a logout.
  void reset() => cart.value = null;

  Future<bool> _send(
    Future<EAppCart> Function() call,
    String fallback,
  ) async {
    if (_token == null) {
      errorMessage.value = 'Please sign in again.';
      return false;
    }

    isUpdating.value = true;
    errorMessage.value = null;
    try {
      cart.value = await call();
      return true;
    } on ShopException catch (error) {
      errorMessage.value = error.message;
      return false;
    } catch (_) {
      errorMessage.value = fallback;
      return false;
    } finally {
      isUpdating.value = false;
    }
  }
}
