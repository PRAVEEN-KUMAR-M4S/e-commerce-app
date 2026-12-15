import 'package:flutter/material.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/device_utility.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/helper/helper_fun.dart';
import 'package:iconsax/iconsax.dart';

class CustomSearchBar extends StatelessWidget {
  final String text;
  final IconData? icon;
  final bool showBorder, showBackground;
  final VoidCallback? onTap;
  const CustomSearchBar({
    super.key,
    required this.text,
    this.icon = Iconsax.search_normal,
    this.showBorder = true,
    this.showBackground = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dark = EAppHelperFun.isDarkMode(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: EAppSizes.defaultSpace),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(EAppSizes.cardRaiusLg),
        child: Container(
          width: EAppDeviceUtls.getScreenWidth(context),
          padding: const EdgeInsets.all(EAppSizes.md),
          decoration: BoxDecoration(
              color: showBackground
                  ? dark
                      ? EAppColor.dark
                      : EAppColor.light
                  : EAppColor.transperent,
              borderRadius: BorderRadius.circular(EAppSizes.cardRaiusLg),
              border: showBorder ? Border.all(color: EAppColor.grey) : null),
          child: Row(
            children: [
              Icon(
                icon,
                color: dark ? EAppColor.light : EAppColor.darkerGrey,
              ),
              const SizedBox(
                width: EAppSizes.spaceBtItems,
              ),
              Text(text, style: Theme.of(context).textTheme.bodyMedium)
            ],
          ),
        ),
      ),
    );
  }
}
