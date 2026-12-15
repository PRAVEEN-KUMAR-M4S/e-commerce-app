import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:iconsax/iconsax.dart';

import '../store/store_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: EAppBar(title: const Text('Wishlist')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(EAppSizes.spaceBtSections),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Iconsax.heart,
                size: 64,
                color: EAppColor.darkGrey.withOpacity(0.5),
              ),
              const SizedBox(height: EAppSizes.md),
              Text(
                'Your wishlist is empty.',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: EAppSizes.sm),
              Text(
                'Saved products will show here.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: EAppSizes.md),
              OutlinedButton(
                onPressed: () =>
                    Get.to(() => const StoreScreen(showBack: true)),
                child: const Text('Browse products'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
