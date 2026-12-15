import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/helper/date_time.dart';
import 'package:grocery_app/utils/helper/money.dart';
import 'package:iconsax/iconsax.dart';

import '../../../payment/controllers/payment_controller.dart';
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
  final _orderController = Get.find<OrderController>();
  final _payment = Get.find<PaymentController>();
  Worker? _outcomeWorker;

  @override
  void initState() {
    super.initState();
    // The payment ends later, in a Razorpay callback. Listen for the result.
    _outcomeWorker = ever<EAppPaymentOutcome?>(_payment.outcome, (value) async {
      if (value == null || value.orderId != _order.id) return;
      if (value.paid) await _refresh();
      _showMessage(value.message);
    });
  }

  @override
  void dispose() {
    _outcomeWorker?.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final fresh = await _orderController.loadOrder(_order.id);
    if (fresh != null && mounted) {
      setState(() => _order = fresh);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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
              child: _PaymentBlock(
                order: _order,
                payment: _payment,
              ),
            ),
            const SizedBox(height: EAppSizes.md),
            Text(
              'Order id: ${_order.id}',
              style:
                  theme.textTheme.labelSmall?.apply(color: EAppColor.darkGrey),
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

/// The Pay button, or the paid note. Watches [PaymentController.isBusy].
class _PaymentBlock extends StatelessWidget {
  const _PaymentBlock({required this.order, required this.payment});

  final EAppOrder order;
  final PaymentController payment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (!order.isPending) {
      return Row(
        children: [
          const Icon(Iconsax.tick_circle, color: EAppColor.success, size: 18),
          const SizedBox(width: EAppSizes.sm),
          Text('This order is paid.', style: theme.textTheme.bodyMedium),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pay with Razorpay to confirm this order.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: EAppSizes.md),
        Obx(() {
          final busy = payment.isBusy.value;
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: busy ? null : () => payment.pay(order),
              child: busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text('Pay ${formatMoney(order.total)}'),
            ),
          );
        }),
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
