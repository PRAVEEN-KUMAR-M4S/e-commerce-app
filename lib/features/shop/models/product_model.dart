/// One product from the backend.
class EAppProduct {
  const EAppProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.price,
    required this.effectivePrice,
    required this.unit,
    required this.stockQuantity,
    required this.isAvailable,
    required this.isInStock,
    this.discountPrice,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final double price;
  final double? discountPrice;

  /// The price the customer pays. It is [discountPrice] when a discount runs.
  final double effectivePrice;
  final String? imageUrl;
  final String unit;
  final int stockQuantity;
  final bool isAvailable;
  final bool isInStock;

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  factory EAppProduct.fromJson(Map<String, dynamic> json) {
    return EAppProduct(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: _toDouble(json['price']),
      discountPrice: json['discount_price'] == null
          ? null
          : _toDouble(json['discount_price']),
      effectivePrice: _toDouble(json['effective_price'], fallback: json['price']),
      imageUrl: json['image_url'] as String?,
      unit: json['unit'] as String? ?? '',
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
      isAvailable: json['is_available'] as bool? ?? true,
      isInStock: json['is_in_stock'] as bool? ?? false,
    );
  }

  static double _toDouble(Object? value, {Object? fallback}) {
    if (value is num) return value.toDouble();
    if (fallback is num) return fallback.toDouble();
    return double.tryParse('$value') ?? 0;
  }
}

/// One page of the product list.
class EAppProductPage {
  const EAppProductPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.pages,
  });

  final List<EAppProduct> items;
  final int total;
  final int page;
  final int pageSize;
  final int pages;

  factory EAppProductPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return EAppProductPage(
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(EAppProduct.fromJson)
              .toList()
          : const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['page_size'] as num?)?.toInt() ?? 20,
      pages: (json['pages'] as num?)?.toInt() ?? 1,
    );
  }
}
