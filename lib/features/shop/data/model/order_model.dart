import 'package:grocery_app/features/shop/domain/entities/order.dart';

double _toDouble(Object? value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

/// Delivery details in the API shape.
class DeliveryModel {
  const DeliveryModel({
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

  factory DeliveryModel.fromJson(Map<String, dynamic> json) {
    return DeliveryModel(
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      address: json['address'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
    );
  }

  factory DeliveryModel.fromEntity(EAppDelivery delivery) {
    return DeliveryModel(
      name: delivery.name,
      phone: delivery.phone,
      address: delivery.address,
      pincode: delivery.pincode,
    );
  }

  EAppDelivery toEntity() => EAppDelivery(
        name: name,
        phone: phone,
        address: address,
        pincode: pincode,
      );
}

class OrderItemModel {
  const OrderItemModel({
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

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      productId: json['product_id'] as String?,
      name: json['name'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: _toDouble(json['unit_price']),
      lineTotal: _toDouble(json['line_total']),
    );
  }

  EAppOrderItem toEntity() => EAppOrderItem(
        productId: productId,
        name: name,
        unit: unit,
        quantity: quantity,
        unitPrice: unitPrice,
        lineTotal: lineTotal,
      );
}

/// One order row from the API. Status is `pending` until payment succeeds.
class OrderModel {
  const OrderModel({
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
  final List<OrderItemModel> items;
  final int itemCount;
  final int totalQuantity;
  final double total;
  final DeliveryModel delivery;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return OrderModel(
      id: json['id'] as String,
      status: json['status'] as String? ?? 'pending',
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(OrderItemModel.fromJson)
              .toList()
          : const [],
      itemCount: (json['item_count'] as num?)?.toInt() ?? 0,
      totalQuantity: (json['total_quantity'] as num?)?.toInt() ?? 0,
      total: _toDouble(json['total']),
      delivery: DeliveryModel.fromJson(
        json['delivery'] is Map<String, dynamic>
            ? json['delivery'] as Map<String, dynamic>
            : const {},
      ),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
    );
  }

  EAppOrder toEntity() => EAppOrder(
        id: id,
        status: status,
        items: items.map((item) => item.toEntity()).toList(),
        itemCount: itemCount,
        totalQuantity: totalQuantity,
        total: total,
        delivery: delivery.toEntity(),
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
}

/// One page of the order list from the API.
class OrderPageModel {
  const OrderPageModel({
    required this.items,
    required this.total,
    required this.page,
    required this.pages,
  });

  final List<OrderModel> items;
  final int total;
  final int page;
  final int pages;

  factory OrderPageModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return OrderPageModel(
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(OrderModel.fromJson)
              .toList()
          : const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pages: (json['pages'] as num?)?.toInt() ?? 1,
    );
  }

  EAppOrderPage toEntity() => EAppOrderPage(
        items: items.map((item) => item.toEntity()).toList(),
        total: total,
        page: page,
        pages: pages,
      );
}
