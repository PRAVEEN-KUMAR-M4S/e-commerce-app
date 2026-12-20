import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/core/common/widgets/product_cart/custom_cart_icon.dart';
import 'package:grocery_app/features/shop/domain/entities/product.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_event.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_state.dart';
import 'package:grocery_app/features/shop/presentation/screens/cart/cart_screen.dart';
import 'package:grocery_app/features/shop/presentation/widgets/product_image.dart';
import 'package:grocery_app/features/shop/presentation/widgets/quantity_stepper.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/helper/helper_fun.dart';
import 'package:grocery_app/utils/helper/money.dart';
import 'package:iconsax/iconsax.dart';

class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final EAppProduct product;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  Object? _pendingToken;

  EAppProduct get _product => widget.product;

  int get _maxQuantity => _product.stockQuantity.clamp(1, 99);

  void _add() {
    final token = Object();
    _pendingToken = token;
    context.read<ShopBloc>().add(
          CartItemAdded(
            productId: _product.id,
            quantity: _quantity,
            token: token,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<ShopBloc, ShopState>(
      listener: (context, state) {
        final feedback = state.cart.feedback;
        if (feedback == null || feedback.token != _pendingToken) return;
        _pendingToken = null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              feedback.success
                  ? '${_product.name} added to cart'
                  : feedback.message ?? 'Could not add to cart.',
            ),
            action: feedback.success
                ? SnackBarAction(
                    label: 'View cart',
                    onPressed: () => Get.to(() => const CartScreen()),
                  )
                : null,
          ),
        );
      },
      child: Scaffold(
        appBar: EAppBar(
          showBackArrow: true,
          actions: [
            BlocBuilder<ShopBloc, ShopState>(
              builder: (context, cartState) => EAppCartCounterIcon(
                onPressed: () => Get.to(() => const CartScreen()),
                iconColor: EAppHelperFun.isDarkMode(context)
                    ? EAppColor.white
                    : EAppColor.black,
                count: cartState.cart.itemCount,
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.2,
                child: EAppProductImage(url: _product.imageUrl, radius: 0),
              ),
              Padding(
                padding: const EdgeInsets.all(EAppSizes.defaultSpace),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: EAppSizes.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: EAppColor.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            _product.category,
                            style: theme.textTheme.labelSmall
                                ?.apply(color: EAppColor.primary),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _product.isInStock
                              ? '${_product.stockQuantity} in stock'
                              : 'Out of stock',
                          style: theme.textTheme.labelMedium?.apply(
                            color: _product.isInStock
                                ? EAppColor.success
                                : EAppColor.error,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: EAppSizes.sm),
                    Text(
                      _product.name,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: EAppSizes.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          formatMoney(_product.effectivePrice),
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: EAppColor.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: EAppSizes.sm),
                        if (_product.hasDiscount)
                          Text(
                            formatMoney(_product.price),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: EAppColor.darkGrey,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                      ],
                    ),
                    Text(
                      'per ${_product.unit}',
                      style: theme.textTheme.labelMedium
                          ?.apply(color: EAppColor.darkGrey),
                    ),
                    const SizedBox(height: EAppSizes.spaceBtItems),
                    const Divider(),
                    const SizedBox(height: EAppSizes.spaceBtItems),
                    Text(
                      'Product details',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: EAppSizes.sm),
                    Text(
                      _product.description.isEmpty
                          ? 'No description for this product.'
                          : _product.description,
                      style: theme.textTheme.bodyMedium
                          ?.apply(color: EAppColor.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(EAppSizes.md),
            child: Row(
              children: [
                EAppQuantityStepper(
                  quantity: _quantity,
                  onMinus:
                      _quantity > 1 ? () => setState(() => _quantity--) : null,
                  onPlus: _quantity < _maxQuantity
                      ? () => setState(() => _quantity++)
                      : null,
                ),
                const SizedBox(width: EAppSizes.md),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _product.isInStock ? _add : null,
                    icon: const Icon(Iconsax.shopping_bag, size: 18),
                    label: Text(
                      _product.isInStock ? 'Add to cart' : 'Out of stock',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
