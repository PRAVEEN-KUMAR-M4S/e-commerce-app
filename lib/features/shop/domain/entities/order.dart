import 'package:equatable/equatable.dart';

/// Where the order goes. The backend checks the same rules.
class EAppDelivery extends Equatable {
  const EAppDelivery({
    required this.name,
    required this.phone,
    required this.address,
    required this.pincode,
  });

  final String name;
  final String phone;
  final String address;
  final String pincode;

  @override
  List<Object?> get props => [name, phone, address, pincode];
}

class EAppOrderItem extends Equatable {
  const EAppOrderItem({
    required this.name,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.productId,
  });

  final String? productId;
  final String name;
  final String unit;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  @override
  List<Object?> get props => [
        productId,
        name,
        unit,
        quantity,
        unitPrice,
        lineTotal,
      ];
}

/// One order from the backend. Status is `pending` until payment succeeds.
class EAppOrder extends Equatable {
  const EAppOrder({
    required this.id,
    required this.status,
    required this.items,
    required this.itemCount,
    required this.totalQuantity,
    required this.total,
    required this.delivery,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String status;
  final List<EAppOrderItem> items;
  final int itemCount;
  final int totalQuantity;
  final double total;
  final EAppDelivery delivery;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPending => status == 'pending';

  @override
  List<Object?> get props => [
        id,
        status,
        items,
        itemCount,
        totalQuantity,
        total,
        delivery,
        createdAt,
        updatedAt,
      ];
}

/// One page of the order list.
class EAppOrderPage extends Equatable {
  const EAppOrderPage({
    required this.items,
    required this.total,
    required this.page,
    required this.pages,
  });

  final List<EAppOrder> items;
  final int total;
  final int page;
  final int pages;

  @override
  List<Object?> get props => [items, total, page, pages];
}
