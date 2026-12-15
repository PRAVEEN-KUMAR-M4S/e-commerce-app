import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/helper/date_time.dart';
import 'package:grocery_app/utils/helper/money.dart';
import 'package:iconsax/iconsax.dart';

import '../../controller/order_controller.dart';
import '../../models/order_model.dart';
import '../../widgets/order_status_chip.dart';

/// One order: items, delivery address, total and the payment step.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.order,
    this.justPlaced = false,
  });

  final EAppOrder order;
  final bool justPlaced;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late EAppOrder _order = widget.order;

  Future<void> _refresh() async {
    final fresh = await Get.find<OrderController>().loadOrder(_order.id);
    if (fresh != null && mounted) {
      setState(() => _order = fresh);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final shortId = _order.id.split('-').first.toUpperCase();

    return Scaffold(
      appBar: EAppBar(
        showBackArrow: true,
        title: Text('Order #$shortId'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(EAppSizes.defaultSpace),
          children: [
            if (widget.justPlaced) ...[
              _PlacedBanner(status: _order.status),
              const SizedBox(height: EAppSizes.md),
            ],
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatOrderDate(_order.createdAt),
                    style: theme.textTheme.labelMedium
                        ?.apply(color: EAppColor.darkGrey),
                  ),
                ),
                EAppOrderStatusChip(status: _order.status),
              ],
            ),
            const SizedBox(height: EAppSizes.md),
            _Section(
              title: 'Items',
              child: Column(
                children: [
                  for (var i = 0; i < _order.items.length; i++) ...[
                    if (i > 0) const Divider(),
                    _ItemRow(item: _order.items[i]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: EAppSizes.md),
            _Section(
              title: 'Total',
              child: Row(
                children: [
                  Text('Order total', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Text(
                    formatMoney(_order.total),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: EAppColor.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: EAppSizes.md),
            _Section(
              title: 'Delivery address',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _order.delivery.name,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _order.delivery.phone,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_order.delivery.address}, ${_order.delivery.pincode}',
                    style: theme.textTheme.bodyMedium
                        ?.apply(color: EAppColor.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: EAppSizes.md),
            _Section(
              title: 'Payment',
              child: _PaymentNote(isPending: _order.isPending),
            ),
            const SizedBox(height: EAppSizes.md),
            Text(
              'Order id: ${_order.id}',
              style: theme.textTheme.labelSmall
                  ?.apply(color: EAppColor.darkGrey),
            ),
            const SizedBox(height: EAppSizes.xl),
          ],
        ),
      ),
    );
  }
}

class _PlacedBanner extends StatelessWidget {
  const _PlacedBanner({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(EAppSizes.md),
      decoration: BoxDecoration(
        color: EAppColor.success.withOpacity(0.1),
        borderRadius: BorderRadius.circular(EAppSizes.cardRaiusMd),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.tick_circle, color: EAppColor.success),
          const SizedBox(width: EAppSizes.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order placed',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  status == 'pending'
                      ? 'Your order is waiting for payment.'
                      : 'Your order is confirmed.',
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});

  final EAppOrderItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${formatMoney(item.unitPrice)} / ${item.unit}',
                  style: theme.textTheme.labelSmall
                      ?.apply(color: EAppColor.darkGrey),
                ),
              ],
            ),
          ),
          Text('× ${item.quantity}', style: theme.textTheme.bodyMedium),
          const SizedBox(width: EAppSizes.md),
          Text(
            formatMoney(item.lineTotal),
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _PaymentNote extends StatelessWidget {
  const _PaymentNote({required this.isPending});

  final bool isPending;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (!isPending) {
      return Row(
        children: [
          const Icon(Iconsax.tick_circle, color: EAppColor.success, size: 18),
          const SizedBox(width: EAppSizes.sm),
          Text('This order is paid.', style: theme.textTheme.bodyMedium),
        ],
      );
    }

    // Razorpay is not connected yet. After it is:
    // 1. POST /orders/{id}/payment with the access token.
    //    The reply has razorpay_key_id, razorpay_order_id, amount, currency.
    // 2. Open Razorpay Checkout on the device with those values.
    // 3. POST /orders/{id}/payment/verify with razorpay_order_id,
    //    razorpay_payment_id and razorpay_signature.
    // 4. Reload this order and show the new status.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Payment is not connected yet.',
          style: theme.textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'This order stays pending until you pay with Razorpay.',
          style: theme.textTheme.labelSmall
              ?.apply(color: EAppColor.textSecondary),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(EAppSizes.md),
      decoration: BoxDecoration(
        border: Border.all(color: EAppColor.borderSecondary),
        borderRadius: BorderRadius.circular(EAppSizes.cardRaiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: EAppSizes.sm),
          child,
        ],
      ),
    );
  }
}
