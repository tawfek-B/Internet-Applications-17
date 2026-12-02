import '../core/api_config.dart';
import '../core/formatter.dart';

class ProductModel {
  final int id;
  final String name;
  final String description;
  final num price;
  final String category;
  final int stock;
  final String imageUrl;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.stock,
    required this.imageUrl,
  });

  /// 82.00 -> "82", 65.92 -> "65.92"
  String get priceText => Fmt.amount(price);

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: Fmt.toNum(json['id']).toInt(),
    name: json['name']?.toString() ?? '',
    description: json['description']?.toString() ?? '',
    price: Fmt.toNum(json['price']),
    category: json['category']?.toString() ?? '',
    stock: Fmt.toNum(json['stock']).toInt(),
    imageUrl: ApiConfig.fixUrl(json['image_url']?.toString() ?? ''),
  );
}
