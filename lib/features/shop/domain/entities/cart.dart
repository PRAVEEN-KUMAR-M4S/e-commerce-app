import 'package:equatable/equatable.dart';

/// One line in the cart. The price comes from the server, never from the app.
class EAppCartItem extends Equatable {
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

  @override
  List<Object?> get props => [
        productId,
        name,
        imageUrl,
        unit,
        quantity,
        unitPrice,
        lineTotal,
        stockQuantity,
        isInStock,
      ];
}

/// The cart of the signed-in user.
class EAppCart extends Equatable {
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

  @override
  List<Object?> get props => [id, items, itemCount, totalQuantity, subtotal];
}
