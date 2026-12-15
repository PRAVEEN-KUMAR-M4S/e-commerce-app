import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/features/shop/controller/cart_controller.dart';
import 'package:grocery_app/features/shop/screens/home/home.dart';
import 'package:grocery_app/features/shop/screens/profile/profile_screen.dart';
import 'package:grocery_app/features/shop/screens/store/store_screen.dart';
import 'package:grocery_app/features/shop/screens/wishlist/wishlist_screen.dart';

import 'package:iconsax/iconsax.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationMenuController());
    return Scaffold(
      bottomNavigationBar: Obx(
        () => NavigationBar(
            height: 70,
            selectedIndex: controller.selectedIndex.value,
            elevation: 0,
            onDestinationSelected: (index) =>
                controller.selectedIndex.value = index,
            destinations: const [
              NavigationDestination(icon: Icon(Iconsax.home), label: 'Home'),
              NavigationDestination(icon: Icon(Iconsax.shop), label: 'Store'),
              NavigationDestination(
                  icon: Icon(Iconsax.heart), label: 'WishList'),
              NavigationDestination(icon: Icon(Iconsax.user), label: 'Profile')
            ]),
      ),
      body: Obx(() => controller.screens[controller.selectedIndex.value]),
    );
  }
}

class NavigationMenuController extends GetxController {
  final Rx<int> selectedIndex = 0.obs;
  final screens = const [
    HomeScreen(),
    StoreScreen(),
    WishlistScreen(),
    ProfileScreen(),
  ];

  @override
  void onInit() {
    super.onInit();
    Get.find<CartController>().fetch();
  }
}
