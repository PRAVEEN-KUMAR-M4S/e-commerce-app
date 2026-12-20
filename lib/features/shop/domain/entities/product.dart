import 'package:equatable/equatable.dart';

/// One product from the backend. It has no JSON and no Flutter code.
class EAppProduct extends Equatable {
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

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        category,
        price,
        discountPrice,
        effectivePrice,
        imageUrl,
        unit,
        stockQuantity,
        isAvailable,
        isInStock,
      ];
}

/// One page of the product list.
class EAppProductPage extends Equatable {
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

  @override
  List<Object?> get props => [items, total, page, pageSize, pages];
}
