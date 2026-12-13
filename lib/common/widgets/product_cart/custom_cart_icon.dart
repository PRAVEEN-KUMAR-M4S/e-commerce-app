import 'package:flutter/material.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:iconsax/iconsax.dart';

class EAppCartCounterIcon extends StatelessWidget {
  final VoidCallback onPressed;
  final Color iconColor;
  const EAppCartCounterIcon({
    super.key,
    required this.onPressed,
    required this.iconColor,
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
                '10',
                style: Theme.of(context).textTheme.labelMedium!.apply(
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
