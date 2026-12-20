import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:grocery_app/core/common/widgets/appbar/appbar.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_bloc.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_event.dart';
import 'package:grocery_app/features/shop/presentation/bloc/shop_state.dart';
import 'package:grocery_app/features/shop/presentation/screens/product_details/product_details_screen.dart';
import 'package:grocery_app/features/shop/presentation/widgets/product_card.dart';
import 'package:grocery_app/utils/constants/color.dart';
import 'package:grocery_app/utils/constants/size.dart';
import 'package:iconsax/iconsax.dart';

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

  static const _sorts = {
    'newest': 'Newest',
    'name': 'Name A-Z',
    'price_asc': 'Price: low to high',
    'price_desc': 'Price: high to low',
  };

  @override
  void initState() {
    super.initState();
    final bloc = context.read<ShopBloc>();
    bloc.add(const ProductQueryChanged(''));
    bloc.add(ProductCategoryChanged(widget.initialCategory));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Widget _body(BuildContext context, ProductState state) {
    if (state.isLoading && state.products.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    final error = state.errorMessage;
    if (error != null && state.products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(EAppSizes.spaceBtSections),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(error, textAlign: TextAlign.center),
              const SizedBox(height: EAppSizes.md),
              OutlinedButton(
                onPressed: () =>
                    context.read<ShopBloc>().add(const ProductLoadRequested()),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    final items = state.filtered;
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
          onTap: () => Get.to(() => ProductDetailsScreen(product: product)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopBloc, ShopState>(
      builder: (context, shop) {
        final state = shop.product;
        final categories = state.categories;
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
                  onChanged: (value) =>
                      context.read<ShopBloc>().add(ProductQueryChanged(value)),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search products',
                    prefixIcon: const Icon(Iconsax.search_normal),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _search.clear();
                        context
                            .read<ShopBloc>()
                            .add(const ProductQueryChanged(''));
                      },
                      icon: const Icon(Iconsax.close_circle),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: EAppSizes.md),
              SizedBox(
                height: 40,
                child: ListView.separated(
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
                    final selected = state.category == category;
                    return ChoiceChip(
                      label: Text(isAll ? 'All' : category!),
                      selected: selected,
                      onSelected: (_) => context
                          .read<ShopBloc>()
                          .add(ProductCategoryChanged(category)),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: EAppSizes.defaultSpace,
                  vertical: EAppSizes.sm,
                ),
                child: Row(
                  children: [
                    Text(
                      '${state.filtered.length} products',
                      style: Theme.of(context).textTheme.labelMedium?.apply(
                            color: EAppColor.darkGrey,
                          ),
                    ),
                    const Spacer(),
                    PopupMenuButton<String>(
                      initialValue: state.sort,
                      onSelected: (value) => context
                          .read<ShopBloc>()
                          .add(ProductSortChanged(value)),
                      itemBuilder: (_) => [
                        for (final entry in _sorts.entries)
                          PopupMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          ),
                      ],
                      child: Row(
                        children: [
                          Text(_sorts[state.sort] ?? 'Newest'),
                          const SizedBox(width: EAppSizes.xs),
                          const Icon(Iconsax.sort, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _body(context, state)),
            ],
          ),
        );
      },
    );
  }
}
