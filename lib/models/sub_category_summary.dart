
import '../config/api_config.dart';

class SubCategorySummary {
  final String id;
  final String name;
  final String? description;
  final bool isActive;

  final String? iconUrl;
  final String? imageUrl;
  final List<String> banners;

  final int productsCount;

  const SubCategorySummary({
    required this.id,
    required this.name,
    this.description,
    this.isActive = true,
    this.iconUrl,
    this.imageUrl,
    this.banners = const [],
    this.productsCount = 0,
  });

  factory SubCategorySummary.fromJson(Map<String, dynamic> json) {
    return SubCategorySummary(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
      iconUrl: ApiConfig.buildImageUrl(json['iconUrl'] as String?),
      imageUrl: ApiConfig.buildImageUrl(json['imageUrl'] as String?),
      banners: (json['banners'] as List<dynamic>?)
          ?.map((e) => ApiConfig.buildImageUrl(e as String?))
          .whereType<String>()
          .toList() ??
          const [],
      productsCount: (json['productsCount'] is num)
          ? (json['productsCount'] as num).toInt()
          : 0,
    );
  }
}
