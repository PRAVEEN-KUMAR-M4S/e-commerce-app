import 'package:grocery_app/features/shop/domain/entities/product.dart';

/// One product row from the API. It turns JSON into the domain entity.
class ProductModel {
  const ProductModel({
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
  final double effectivePrice;
  final String? imageUrl;
  final String unit;
  final int stockQuantity;
  final bool isAvailable;
  final bool isInStock;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: _toDouble(json['price']),
      discountPrice: json['discount_price'] == null
          ? null
          : _toDouble(json['discount_price']),
      effectivePrice:
          _toDouble(json['effective_price'], fallback: json['price']),
      imageUrl: json['image_url'] as String?,
      unit: json['unit'] as String? ?? '',
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
      isAvailable: json['is_available'] as bool? ?? true,
      isInStock: json['is_in_stock'] as bool? ?? false,
    );
  }

  EAppProduct toEntity() => EAppProduct(
        id: id,
        name: name,
        description: description,
        category: category,
        price: price,
        discountPrice: discountPrice,
        effectivePrice: effectivePrice,
        imageUrl: imageUrl,
        unit: unit,
        stockQuantity: stockQuantity,
        isAvailable: isAvailable,
        isInStock: isInStock,
      );

  static double _toDouble(Object? value, {Object? fallback}) {
    if (value is num) return value.toDouble();
    if (fallback is num) return fallback.toDouble();
    return double.tryParse('$value') ?? 0;
  }
}

/// One page of the product list from the API.
class ProductPageModel {
  const ProductPageModel({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.pages,
  });

  final List<ProductModel> items;
  final int total;
  final int page;
  final int pageSize;
  final int pages;

  factory ProductPageModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return ProductPageModel(
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(ProductModel.fromJson)
              .toList()
          : const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['page_size'] as num?)?.toInt() ?? 20,
      pages: (json['pages'] as num?)?.toInt() ?? 1,
    );
  }

  EAppProductPage toEntity() => EAppProductPage(
        items: items.map((item) => item.toEntity()).toList(),
        total: total,
        page: page,
        pageSize: pageSize,
        pages: pages,
      );
}
