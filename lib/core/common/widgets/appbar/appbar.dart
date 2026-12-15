import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/device_utility.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:iconsax/iconsax.dart';

class EAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title;
  final bool showBackArrow;
  final IconData? leadingIcon;
  final List<Widget>? actions;
  final VoidCallback? leadingOnpressed;
  final Color? iconColor;
  const EAppBar(
      {super.key,
      this.title,
      this.showBackArrow = false,
      this.leadingIcon,
      this.actions,
      this.leadingOnpressed,
      this.iconColor});

  @override
  Widget build(BuildContext context) {
    // The AppBar theme does not always color the icons, so set them here.
    final color = iconColor ??
        (Theme.of(context).brightness == Brightness.dark
            ? EAppColor.white
            : EAppColor.black);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: EAppSizes.md),
      child: AppBar(
        automaticallyImplyLeading: false,
        leading: showBackArrow
            ? IconButton(
                onPressed: () => Get.back(),
                icon: Icon(Iconsax.arrow_left, color: color))
            : leadingIcon != null
                ? IconButton(
                    onPressed: leadingOnpressed,
                    icon: Icon(leadingIcon, color: color))
                : null,
        title: title,
        actions: actions,
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(EAppDeviceUtls.getAppBarHeight());
}
