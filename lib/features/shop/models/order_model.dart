double _toDouble(Object? value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

/// Where the order goes. The backend checks the same rules.
class EAppDelivery {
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

  Map<String, dynamic> toJson() => {
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'pincode': pincode.trim(),
      };

  factory EAppDelivery.fromJson(Map<String, dynamic> json) {
    return EAppDelivery(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
    );
  }
}

class EAppOrderItem {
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

  factory EAppOrderItem.fromJson(Map<String, dynamic> json) {
    return EAppOrderItem(
      productId: json['product_id'] as String?,
      name: json['name'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: _toDouble(json['unit_price']),
      lineTotal: _toDouble(json['line_total']),
    );
  }
}

/// One order from the backend. Status is `pending` until payment succeeds.
class EAppOrder {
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

  factory EAppOrder.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return EAppOrder(
      id: json['id'] as String,
      status: json['status'] as String? ?? 'pending',
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(EAppOrderItem.fromJson)
              .toList()
          : const [],
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      totalQuantity: (json['total_quantity'] as num?)?.toInt() ?? 0,
      total: _toDouble(json['total']),
      delivery: EAppDelivery.fromJson(
        json['delivery'] is Map<String, dynamic>
            ? json['delivery'] as Map<String, dynamic>
            : const {},
      ),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
    );
  }
}

/// One page of the order list.
class EAppOrderPage {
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

  factory EAppOrderPage.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return EAppOrderPage(
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(EAppOrder.fromJson)
              .toList()
          : const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pages: (json['pages'] as num?)?.toInt() ?? 1,
    );
  }
}
