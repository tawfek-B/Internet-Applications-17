class CartItemModel {
  final int id;
  final int userId;
  final int productId;
  final int quantity;

  CartItemModel({
    required this.id,
    required this.userId,
    required this.productId,
    required this.quantity,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) => CartItemModel(
    id: (json['id'] as num).toInt(),
    userId: (json['user_id'] as num?)?.toInt() ?? 0,
    productId: (json['product_id'] as num).toInt(),
    quantity: (json['quantity'] as num?)?.toInt() ?? 0,
  );
}
