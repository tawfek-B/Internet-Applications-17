import '../core/formatter.dart';
import 'product_model.dart';

class OrderItemModel {
  final int id;
  final int orderId;
  final int productId;
  final int quantity;
  final ProductModel? product; // null in the checkout response

  OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.quantity,
    this.product,
  });

  num get lineTotal => (product?.price ?? 0) * quantity;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final p = json['product'];
    return OrderItemModel(
      id: (json['id'] as num).toInt(),
      orderId: (json['order_id'] as num?)?.toInt() ?? 0,
      productId: (json['product_id'] as num).toInt(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      product: p is Map<String, dynamic> ? ProductModel.fromJson(p) : null,
    );
  }
}

class OrderModel {
  final int id;
  final int userId;
  final String status;
  final num totalPrice;
  final int totalItems;
  final List<OrderItemModel> items;

  OrderModel({
    required this.id,
    required this.userId,
    required this.status,
    required this.totalPrice,
    required this.totalItems,
    required this.items,
  });

  int get totalQuantity => items.fold(0, (sum, i) => sum + i.quantity);

  OrderModel copyWith({String? status}) => OrderModel(
    id: id,
    userId: userId,
    status: status ?? this.status,
    totalPrice: totalPrice,
    totalItems: totalItems,
    items: items,
  );

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final items =
        ((json['order_items'] as List?) ?? [])
            .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
            .toList();

    return OrderModel(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'pending',
      totalPrice:
          json['total_price'] != null
              ? Fmt.toNum(json['total_price'])
              : items.fold<num>(0, (sum, i) => sum + i.lineTotal),
      totalItems:
          json['total_items'] != null
              ? Fmt.toNum(json['total_items']).toInt()
              : items.fold<int>(0, (sum, i) => sum + i.quantity),
      items: items,
    );
  }
}
