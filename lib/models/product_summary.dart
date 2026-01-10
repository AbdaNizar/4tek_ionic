// lib/models/product_summary.dart
import '../config/api_config.dart';

class ProductSummary {
  final String id;
  final String name;
  final String? imageUrl;
  final double price;
  final double? oldPrice;
  final String currency;
  final bool isNew;
  final double ratingAvg;
  final int ratingCount;

  // 🔹 infos marque
  final String? brandId;
  final String? brandName;
  final String? brandIconUrl;

  ProductSummary({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
    this.oldPrice,
    required this.currency,
    required this.isNew,
    required this.ratingAvg,
    required this.ratingCount,
    this.brandId,
    this.brandName,
    this.brandIconUrl,
  });

  factory ProductSummary.fromJson(Map<String, dynamic> json) {
    final brand = json['brand'];
    String? bId;
    String? bName;
    String? bIcon;

    if (brand is Map<String, dynamic>) {
      bId = brand['_id']?.toString();
      bName = brand['name'] as String?;
      bIcon = ApiConfig.buildImageUrl(brand['iconUrl'] as String?);
    }

    return ProductSummary(
      id: json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      imageUrl: ApiConfig.buildImageUrl(json['imageUrl'] as String?),
      price: (json['price'] ?? 0).toDouble(),
      oldPrice: json['oldPrice'] != null
          ? (json['oldPrice'] as num).toDouble()
          : null,
      currency: json['currency'] ?? 'TND',
      isNew: json['isNew'] == true,
      ratingAvg: (json['ratingAvg'] ?? 0).toDouble(),
      ratingCount: (json['ratingCount'] ?? 0) as int,
      brandId: bId,
      brandName: bName,
      brandIconUrl: bIcon,
    );
  }
}
