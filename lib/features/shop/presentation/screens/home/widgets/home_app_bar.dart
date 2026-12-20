import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/core/common/widgets/product_cart/custom_cart_icon.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:grocery_app/features/auth/presentation/bloc/auth_state.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_state.dart';
import 'package:grocery_app/features/shop/presentation/screens/cart/cart_screen.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/text_string.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        final name = user?.fullName?.trim();
        return BlocBuilder<ShopBloc, ShopState>(
          builder: (context, shopState) {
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
                EAppCartCounterIcon(
                  onPressed: () => Get.to(() => const CartScreen()),
                  iconColor: EAppColor.white,
                  count: shopState.cart.itemCount,
                )
              ],
            );
          },
        );
      },
    );
  }
}
