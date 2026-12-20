import 'package:grocery_app/features/shop/domain/entities/cart.dart';

/// One cart line from the API. It turns JSON into the domain entity.
class CartItemModel {
  const CartItemModel({
    required this.productId,
    required this.name,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    required this.stockQuantity,
    required this.isInStock,
    this.imageUrl,
  });

  final String productId;
  final String name;
  final String? imageUrl;
  final String unit;
  final int quantity;
  final double unitPrice;
  final double lineTotal;
  final int stockQuantity;
  final bool isInStock;

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: json['product_id'] as String,
      name: json['name'] as String? ?? '',
      imageUrl: json['image_url'] as String?,
      unit: json['unit'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: _toDouble(json['unit_price']),
      lineTotal: _toDouble(json['line_total']),
      stockQuantity: (json['stock_quantity'] as num?)?.toInt() ?? 0,
      isInStock: json['is_in_stock'] as bool? ?? false,
    );
  }

  EAppCartItem toEntity() => EAppCartItem(
        productId: productId,
        name: name,
        imageUrl: imageUrl,
        unit: unit,
        quantity: quantity,
        unitPrice: unitPrice,
        lineTotal: lineTotal,
        stockQuantity: stockQuantity,
        isInStock: isInStock,
      );

  static double _toDouble(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
}

/// The cart of the signed-in user from the API.
class CartModel {
  const CartModel({
    required this.id,
    required this.items,
    required this.itemCount,
    required this.totalQuantity,
    required this.subtotal,
  });

  final String id;
  final List<CartItemModel> items;
  final int itemCount;
  final int totalQuantity;
  final double subtotal;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return CartModel(
      id: json['id'] as String? ?? '',
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(CartItemModel.fromJson)
              .toList()
          : const [],
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      totalQuantity: (json['total_quantity'] as num?)?.toInt() ?? 0,
      subtotal: json['subtotal'] is num
          ? (json['subtotal'] as num).toDouble()
          : 0,
    );
  }

  EAppCart toEntity() => EAppCart(
        id: id,
        items: items.map((item) => item.toEntity()).toList(),
        itemCount: itemCount,
        totalQuantity: totalQuantity,
        subtotal: subtotal,
      );
}
