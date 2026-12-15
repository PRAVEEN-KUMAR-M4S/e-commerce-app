import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:grocery_app/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:iconsax/iconsax.dart';

import '../../controller/product_controller.dart';
import '../../widgets/product_card.dart';
import '../product_details/product_details_screen.dart';

/// All products, with search, category filter and sort.
class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key, this.showBack = false, this.initialCategory});

  final bool showBack;
  final String? initialCategory;

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final _search = TextEditingController();
  final _controller = Get.find<ProductController>();

  static const _sorts = {
    'newest': 'Newest',
    'name': 'Name A-Z',
    'price_asc': 'Price: low to high',
    'price_desc': 'Price: high to low',
  };

  @override
  void initState() {
    super.initState();
    _controller.setQuery('');
    _controller.setCategory(widget.initialCategory);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: EAppBar(
        showBackArrow: widget.showBack,
        title: const Text('Store'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: EAppSizes.defaultSpace,
            ),
            child: TextField(
              controller: _search,
              onChanged: _controller.setQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search products',
                prefixIcon: const Icon(Iconsax.search_normal),
                suffixIcon: IconButton(
                  onPressed: () {
                    _search.clear();
                    _controller.setQuery('');
                  },
                  icon: const Icon(Iconsax.close_circle),
                ),
              ),
            ),
          ),
          const SizedBox(height: EAppSizes.md),
          SizedBox(
            height: 40,
            child: Obx(() {
              final categories = _controller.categories;
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: EAppSizes.defaultSpace,
                ),
                itemCount: categories.length + 1,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: EAppSizes.sm),
                itemBuilder: (_, index) {
                  final isAll = index == 0;
                  final category = isAll ? null : categories[index - 1];
                  final selected = _controller.category.value == category;
                  return ChoiceChip(
                    label: Text(isAll ? 'All' : category!),
                    selected: selected,
                    onSelected: (_) => _controller.setCategory(category),
                  );
                },
              );
            }),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: EAppSizes.defaultSpace,
              vertical: EAppSizes.sm,
            ),
            child: Obx(() {
              final count = _controller.filtered.length;
              return Row(
                children: [
                  Text(
                    '$count products',
                    style: Theme.of(context).textTheme.labelMedium?.apply(
                          color: EAppColor.darkGrey,
                        ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    initialValue: _controller.sort.value,
                    onSelected: _controller.setSort,
                    itemBuilder: (_) => [
                      for (final entry in _sorts.entries)
                        PopupMenuItem(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                    ],
                    child: Row(
                      children: [
                        Text(_sorts[_controller.sort.value] ?? 'Newest'),
                        const SizedBox(width: EAppSizes.xs),
                        const Icon(Iconsax.sort, size: 16),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              if (_controller.isLoading.value &&
                  _controller.products.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              final error = _controller.errorMessage.value;
              if (error != null && _controller.products.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(EAppSizes.spaceBtSections),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(error, textAlign: TextAlign.center),
                        const SizedBox(height: EAppSizes.md),
                        OutlinedButton(
                          onPressed: _controller.load,
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final items = _controller.filtered;
              if (items.isEmpty) {
                return const Center(child: Text('No products found.'));
              }

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(
                  EAppSizes.defaultSpace,
                  EAppSizes.sm,
                  EAppSizes.defaultSpace,
                  EAppSizes.xl,
                ),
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
              );
            }),
          ),
        ],
      ),
    );
  }
}
