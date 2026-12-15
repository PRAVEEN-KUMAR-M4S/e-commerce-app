/// One line in the cart. The price comes from the server, never from the app.
class EAppCartItem {
  const EAppCartItem({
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

  bool get canIncrease => quantity < stockQuantity && quantity < 99;

  factory EAppCartItem.fromJson(Map<String, dynamic> json) {
    return EAppCartItem(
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

  static double _toDouble(Object? value) =>
      value is num ? value.toDouble() : double.tryParse('$value') ?? 0;
}

/// The cart of the signed-in user.
class EAppCart {
  const EAppCart({
    required this.id,
    required this.items,
    required this.itemCount,
    required this.totalQuantity,
    required this.subtotal,
  });

  final String id;
  final List<EAppCartItem> items;
  final int itemCount;
  final int totalQuantity;
  final double subtotal;

  bool get isEmpty => items.isEmpty;

  factory EAppCart.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return EAppCart(
      id: json['id'] as String? ?? '',
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(EAppCartItem.fromJson)
              .toList()
          : const [],
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      totalQuantity: (json['total_quantity'] as num?)?.toInt() ?? 0,
      subtotal: json['subtotal'] is num
          ? (json['subtotal'] as num).toDouble()
          : 0,
    );
  }
}
