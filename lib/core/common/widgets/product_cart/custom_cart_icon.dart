import 'package:flutter/material.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:iconsax/iconsax.dart';

class EAppCartCounterIcon extends StatelessWidget {
  final VoidCallback onPressed;
  final Color iconColor;
  final int count;
  const EAppCartCounterIcon({
    super.key,
    required this.onPressed,
    required this.iconColor,
    this.count = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
            onPressed: onPressed,
            icon: Icon(
              Iconsax.shopping_bag,
              color: iconColor,
            )),
        if (count > 0)
          Positioned(
            right: 0,
            child: Container(
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: EAppColor.black.withOpacity(0.7)),
              child: Center(
                child: Text(
                  count > 99 ? '99+' : '$count',
                  style: Theme.of(context).textTheme.labelSmall!.apply(
                        color: EAppColor.white,
                      ),
                ),
              ),
            ),
          )
      ],
    );
  }
}
