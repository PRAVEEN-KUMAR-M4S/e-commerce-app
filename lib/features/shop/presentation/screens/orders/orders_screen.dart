import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/features/shop/domain/entities/order.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_event.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_state.dart';
import 'package:grocery_app/features/shop/presentation/screens/orders/order_details_screen.dart';
import 'package:grocery_app/features/shop/presentation/widgets/order_status_chip.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/helper/date_time.dart';
import 'package:grocery_app/utils/helper/money.dart';
import 'package:iconsax/iconsax.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ShopBloc>().add(const OrdersLoadRequested());
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<ShopBloc>();
    final done = bloc.stream.firstWhere((state) => !state.orders.isLoading);
    bloc.add(const OrdersLoadRequested());
    await done;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: EAppBar(showBackArrow: true, title: const Text('My orders')),
      body: BlocBuilder<ShopBloc, ShopState>(
        builder: (context, shopState) {
          final state = shopState.orders;
          if (state.isLoading && state.orders.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          final error = state.errorMessage;
          if (error != null && state.orders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(EAppSizes.spaceBtSections),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error, textAlign: TextAlign.center),
                    const SizedBox(height: EAppSizes.md),
                    OutlinedButton(
                      onPressed: () => context
                          .read<ShopBloc>()
                          .add(const OrdersLoadRequested()),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state.orders.isEmpty) {
            return const _EmptyOrders();
          }

          return RefreshIndicator(
            onRefresh: () => _refresh(context),
            child: ListView.separated(
              padding: const EdgeInsets.all(EAppSizes.defaultSpace),
              itemCount: state.orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: EAppSizes.md),
              itemBuilder: (_, index) {
                final order = state.orders[index];
                return _OrderTile(
                  order: order,
                  onTap: () => Get.to(() => OrderDetailsScreen(order: order)),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _OrderTile extends StatelessWidget {
  const _OrderTile({required this.order, required this.onTap});

  final EAppOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shortId = order.id.split('-').first.toUpperCase();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(EAppSizes.cardRaiusMd),
      child: Container(
        padding: const EdgeInsets.all(EAppSizes.md),
        decoration: BoxDecoration(
          border: Border.all(color: EAppColor.borderSecondary),
          borderRadius: BorderRadius.circular(EAppSizes.cardRaiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Order #$shortId',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                EAppOrderStatusChip(status: order.status),
              ],
            ),
            const SizedBox(height: EAppSizes.xs),
            Text(
              formatOrderDate(order.createdAt),
              style:
                  theme.textTheme.labelSmall?.apply(color: EAppColor.darkGrey),
            ),
            const SizedBox(height: EAppSizes.sm),
            Row(
              children: [
                Icon(
                  Iconsax.shopping_bag,
                  size: 14,
                  color: EAppColor.darkGrey,
                ),
                const SizedBox(width: 4),
                Text(
                  '${order.itemCount} items',
                  style: theme.textTheme.labelMedium,
                ),
                const Spacer(),
                Text(
                  formatMoney(order.total),
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 4),
                const Icon(Iconsax.arrow_right_3, size: 14),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(EAppSizes.spaceBtSections),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Iconsax.receipt_item,
              size: 64,
              color: EAppColor.darkGrey.withOpacity(0.5),
            ),
            const SizedBox(height: EAppSizes.md),
            Text(
              'You have no orders yet.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: EAppSizes.sm),
            Text(
              'Add products to the cart and place an order.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: EAppSizes.md),
            OutlinedButton(
              onPressed: () => Get.back(),
              child: const Text('Back to shopping'),
            ),
          ],
        ),
      ),
    );
  }
}
