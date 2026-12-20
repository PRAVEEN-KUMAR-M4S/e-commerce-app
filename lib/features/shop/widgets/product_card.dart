import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';

import '../../../utils/constants/color.dart';
import '../../../utils/constants/size.dart';
import '../../../utils/helper/money.dart';
import '../domain/entities/product.dart';
import '../presentation/bloc/cart_bloc.dart';
import '../presentation/bloc/cart_event.dart';
import '../presentation/bloc/cart_state.dart';
import 'product_image.dart';

/// A product tile for the home and store grids.
class EAppProductCard extends StatefulWidget {
  const EAppProductCard({super.key, required this.product, this.onTap});

  final EAppProduct product;
  final VoidCallback? onTap;

  @override
  State<EAppProductCard> createState() => _EAppProductCardState();
}

class _EAppProductCardState extends State<EAppProductCard> {
  Object? _pendingToken;

  void _add(BuildContext context) {
    final token = Object();
    _pendingToken = token;
    context.read<CartBloc>().add(
          CartItemAdded(productId: widget.product.id, token: token),
        );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final theme = Theme.of(context);
    return BlocListener<CartBloc, CartState>(
      listener: (context, state) {
        final feedback = state.feedback;
        if (feedback == null || feedback.token != _pendingToken) return;
        _pendingToken = null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              feedback.success
                  ? '${product.name} added to cart'
                  : feedback.message ?? 'Could not add to cart.',
            ),
          ),
        );
      },
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(EAppSizes.cardRaiusMd),
        child: Container(
          padding: const EdgeInsets.all(EAppSizes.sm),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(EAppSizes.cardRaiusMd),
            border: Border.all(color: EAppColor.borderSecondary),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1.2,
                child: EAppProductImage(url: product.imageUrl),
              ),
              const SizedBox(height: EAppSizes.sm),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                'per ${product.unit}',
                style: theme.textTheme.labelSmall
                    ?.apply(color: EAppColor.darkGrey),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          formatMoney(product.effectivePrice),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (product.hasDiscount) ...[
                          const SizedBox(width: EAppSizes.xs),
                          Flexible(
                            child: Text(
                              formatMoney(product.price),
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: EAppColor.darkGrey,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 32,
                    width: 32,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed:
                          product.isInStock ? () => _add(context) : null,
                      style: IconButton.styleFrom(
                        backgroundColor: EAppColor.primary,
                        foregroundColor: EAppColor.white,
                        disabledBackgroundColor: EAppColor.buttonDisabled,
                      ),
                      icon: const Icon(Iconsax.add, size: 16),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
