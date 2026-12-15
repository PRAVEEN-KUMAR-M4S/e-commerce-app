import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/core/common/widgets/product_cart/custom_cart_icon.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:grocery_app/features/shop/controller/cart_controller.dart';
import 'package:grocery_app/features/shop/screens/cart/cart_screen.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/text_string.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();

    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final name = state.user?.fullName?.trim();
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
                name == null || name.isEmpty ? 'Welcome' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall!
                    .apply(color: EAppColor.white),
              )
            ],
          ),
          actions: [
            Obx(() => EAppCartCounterIcon(
                  onPressed: () => Get.to(() => const CartScreen()),
                  iconColor: EAppColor.white,
                  count: cart.itemCount,
                ))
          ],
        );
      },
    );
  }
}
