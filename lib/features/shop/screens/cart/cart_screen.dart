import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/helper/money.dart';
import 'package:iconsax/iconsax.dart';

import '../../controller/cart_controller.dart';
import '../../models/cart_model.dart';
import '../../widgets/product_image.dart';
import '../../widgets/quantity_stepper.dart';
import '../checkout/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cart = Get.find<CartController>();

  @override
  void initState() {
    super.initState();
    _cart.fetch();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _change(EAppCartItem item, int quantity) async {
    final ok = await _cart.setQuantity(item.productId, quantity);
    if (!ok && mounted) {
      _showMessage(_cart.errorMessage.value ?? 'Could not change quantity.');
    }
  }

  Future<void> _remove(EAppCartItem item) async {
    final ok = await _cart.remove(item.productId);
    if (!ok && mounted) {
      _showMessage(_cart.errorMessage.value ?? 'Could not remove the item.');
    }
  }

  Future<void> _clear() async {
    await _cart.clear();
    final error = _cart.errorMessage.value;
    if (error != null && mounted) _showMessage(error);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: EAppBar(
        showBackArrow: true,
        title: const Text('My cart'),
        actions: [
          Obx(() => _cart.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: _clear,
                  tooltip: 'Empty cart',
                  icon: const Icon(Iconsax.trash),
                )),
        ],
      ),
      body: Obx(() {
        if (_cart.isLoading.value && _cart.cart.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final error = _cart.errorMessage.value;
        if (error != null && _cart.cart.value == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(EAppSizes.spaceBtSections),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error, textAlign: TextAlign.center),
                  const SizedBox(height: EAppSizes.md),
                  OutlinedButton(
                    onPressed: _cart.fetch,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }

        if (_cart.isEmpty) return const _EmptyCart();

        final items = _cart.cart.value!.items;
        return ListView.separated(
          padding: const EdgeInsets.all(EAppSizes.defaultSpace),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: EAppSizes.md),
          itemBuilder: (_, index) {
            final item = items[index];
            return _CartTile(
              item: item,
              onMinus: item.quantity > 1
                  ? () => _change(item, item.quantity - 1)
                  : null,
              onPlus: item.canIncrease
                  ? () => _change(item, item.quantity + 1)
                  : null,
              onRemove: () => _remove(item),
            );
          },
        );
      }),
      bottomNavigationBar: Obx(() {
        final cart = _cart.cart.value;
        if (cart == null || cart.isEmpty) return const SizedBox.shrink();

        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(EAppSizes.md),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: EAppColor.borderSecondary)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      'Subtotal',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    Text(
                      formatMoney(cart.subtotal),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: EAppColor.primary,
                          ),
                    ),
                  ],
                ),
                Text(
                  'Prices come from the server. Delivery is added at checkout.',
                  style: Theme.of(context).textTheme.labelSmall?.apply(
                        color: EAppColor.darkGrey,
                      ),
                ),
                const SizedBox(height: EAppSizes.sm),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.to(() => const CheckoutScreen()),
                    child: const Text('Checkout'),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({
    required this.item,
    this.onMinus,
    this.onPlus,
    required this.onRemove,
  });

  final EAppCartItem item;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(EAppSizes.sm),
      decoration: BoxDecoration(
        border: Border.all(color: EAppColor.borderSecondary),
        borderRadius: BorderRadius.circular(EAppSizes.cardRaiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EAppProductImage(url: item.imageUrl, width: 72, height: 72),
          const SizedBox(width: EAppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      onPressed: onRemove,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Iconsax.trash, size: 18),
                    ),
                  ],
                ),
                Text(
                  '${formatMoney(item.unitPrice)} / ${item.unit}',
                  style: theme.textTheme.labelSmall
                      ?.apply(color: EAppColor.darkGrey),
                ),
                const SizedBox(height: EAppSizes.sm),
                Row(
                  children: [
                    EAppQuantityStepper(
                      quantity: item.quantity,
                      onMinus: onMinus,
                      onPlus: onPlus,
                    ),
                    const Spacer(),
                    Text(
                      formatMoney(item.lineTotal),
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(EAppSizes.spaceBtSections),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Iconsax.shopping_cart,
              size: 64,
              color: EAppColor.darkGrey.withOpacity(0.5),
            ),
            const SizedBox(height: EAppSizes.md),
            Text(
              'Your cart is empty.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: EAppSizes.sm),
            Text(
              'Add products from the store.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: EAppSizes.md),
            OutlinedButton(
              onPressed: () => Get.back(),
              child: const Text('Browse products'),
            ),
          ],
        ),
      ),
    );
  }
}
