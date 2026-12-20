import 'package:equatable/equatable.dart';
import 'package:grocery_app/features/shop/domain/entities/product.dart';

/// The product list and the filters on the device.
class ProductState extends Equatable {
  const ProductState({
    this.products = const [],
    this.isLoading = false,
    this.errorMessage,
    this.query = '',
    this.category,
    this.sort = 'newest',
  });

  final List<EAppProduct> products;
  final bool isLoading;
  final String? errorMessage;
  final String query;
  final String? category;
  final String sort;

  List<String> get categories {
    final seen = <String>{};
    for (final product in products) {
      if (product.category.isNotEmpty) seen.add(product.category);
    }
    final list = seen.toList()..sort();
    return list;
  }

  /// Products after the search text, the category and the sort choice.
  List<EAppProduct> get filtered {
    final text = query.trim().toLowerCase();
    final only = category;

    final list = products.where((product) {
      final matchesText = text.isEmpty ||
          product.name.toLowerCase().contains(text) ||
          product.category.toLowerCase().contains(text);
      final matchesCategory = only == null || product.category == only;
      return matchesText && matchesCategory;
    }).toList();

    switch (sort) {
      case 'price_asc':
        list.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
      case 'price_desc':
        list.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
      case 'name':
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      default:
        break;
    }
    return list;
  }

  ProductState copyWith({
    List<EAppProduct>? products,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? query,
    String? category,
    bool clearCategory = false,
    String? sort,
  }) {
    return ProductState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      sort: sort ?? this.sort,
    );
  }

  @override
  List<Object?> get props => [
        products,
        isLoading,
        errorMessage,
        query,
        category,
        sort,
      ];
}
