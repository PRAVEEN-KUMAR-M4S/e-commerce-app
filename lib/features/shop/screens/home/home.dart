import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:grocery_app/core/common/widgets/custom_shapes/container/circular_container_widget.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:grocery_app/utils/constants/text_string.dart';
import '../../controller/cart_controller.dart';
import '../../controller/product_controller.dart';
import '../../widgets/product_card.dart';
import 'widgets/custom_search_bar.dart';
import 'widgets/home_app_bar.dart';
import '../product_details/product_details_screen.dart';
import '../store/store_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final products = Get.find<ProductController>();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          await products.load();
          await Get.find<CartController>().fetch();
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Header(controller: products)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  EAppSizes.defaultSpace,
                  EAppSizes.spaceBtSections,
                  EAppSizes.defaultSpace,
                  EAppSizes.spaceBtItems,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Popular products',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    TextButton(
                      onPressed: () =>
                          Get.to(() => const StoreScreen(showBack: true)),
                      child: const Text('View all'),
                    ),
                  ],
                ),
              ),
            ),
            Obx(() {
              if (products.isLoading.value && products.products.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(EAppSizes.spaceBtSections),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }

              final error = products.errorMessage.value;
              if (error != null && products.products.isEmpty) {
                return SliverToBoxAdapter(
                  child: _ErrorBox(message: error, onRetry: products.load),
                );
              }

              final items = products.products.take(6).toList();
              if (items.isEmpty) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(EAppSizes.spaceBtSections),
                    child: Center(child: Text('No products yet.')),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: EAppSizes.defaultSpace,
                ),
                sliver: SliverGrid.builder(
                  itemCount: items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: EAppSizes.spaceBtItems,
                    mainAxisSpacing: EAppSizes.spaceBtItems,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (_, index) {
                    final product = items[index];
                    return EAppProductCard(
                      product: product,
                      onTap: () =>
                          Get.to(() => ProductDetailsScreen(product: product)),
                    );
                  },
                ),
              );
            }),
            const SliverToBoxAdapter(child: SizedBox(height: EAppSizes.xl)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.controller});

  final ProductController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top,
        bottom: EAppSizes.lg,
      ),
      decoration: const BoxDecoration(
        color: EAppColor.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            right: -200,
            child: EAppCircularWidget(
              backgroundColor: EAppColor.white.withOpacity(0.1),
            ),
          ),
          Column(
            children: [
              const HomeAppBar(),
              const SizedBox(height: EAppSizes.spaceBtItems),
              CustomSearchBar(
                text: 'Search products',
                onTap: () => Get.to(() => const StoreScreen(showBack: true)),
              ),
              const SizedBox(height: EAppSizes.spaceBtItems),
              Padding(
                padding: const EdgeInsets.only(left: EAppSizes.defaultSpace),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    EAppTextString.popularCategory,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.apply(color: EAppColor.white),
                  ),
                ),
              ),
              const SizedBox(height: EAppSizes.sm),
              SizedBox(
                height: 42,
                child: Obx(() {
                  final categories = controller.categories;
                  return ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: EAppSizes.defaultSpace,
                    ),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: EAppSizes.sm),
                    itemBuilder: (_, index) {
                      final category = categories[index];
                      return InkWell(
                        borderRadius: BorderRadius.circular(100),
                        onTap: () => Get.to(
                          () => StoreScreen(
                            showBack: true,
                            initialCategory: category,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: EAppSizes.md,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: EAppColor.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            category,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.apply(color: EAppColor.white),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(EAppSizes.spaceBtSections),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: EAppSizes.md),
          OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
