import 'package:flutter/material.dart';
import 'package:grocery_app/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/common/widgets/product_cart/custom_cart_icon.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/text_string.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return EAppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            EAppTextString.homeAppBarTitle,
            style: Theme.of(context)
                .textTheme
                .labelMedium!
                .apply(color: EAppColor.grey),
          ),
          Text(
            EAppTextString.homeAppBarsubTitle,
            style: Theme.of(context)
                .textTheme
                .headlineSmall!
                .apply(color: EAppColor.white),
          )
        ],
      ),
      actions: [
        EAppCartCounterIcon(
          onPressed: () {},
          iconColor: EAppColor.white,
        )
      ],
    );
  }
}
