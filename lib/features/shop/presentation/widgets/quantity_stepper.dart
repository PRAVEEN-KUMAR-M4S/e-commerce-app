import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../utils/constants/color.dart';
import '../../../../utils/constants/size.dart';

/// A small minus / quantity / plus control.
class EAppQuantityStepper extends StatelessWidget {
  const EAppQuantityStepper({
    super.key,
    required this.quantity,
    this.onMinus,
    this.onPlus,
  });

  final int quantity;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: EAppColor.borderPrimary),
        borderRadius: BorderRadius.circular(EAppSizes.buttonRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Button(icon: Iconsax.minus, onPressed: onMinus),
          SizedBox(
            width: 32,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          _Button(icon: Iconsax.add, onPressed: onPlus),
        ],
      ),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({required this.icon, this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      iconSize: 16,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon),
    );
  }
}
