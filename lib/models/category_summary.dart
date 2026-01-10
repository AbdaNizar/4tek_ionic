import '../config/api_config.dart';

class CategorySummary {
  final String id;
  final String name;
  final String slug;
  final String? iconUrl;
  final String? imageUrl;

  CategorySummary({
    required this.id,
    required this.name,
    required this.slug,
    this.iconUrl,
    this.imageUrl,
  });

  factory CategorySummary.fromJson(Map<String, dynamic> json) {
    final icon = json['iconUrl'] ?? json['icon'];
    final img = json['imageUrl'] ?? json['image'];

    return CategorySummary(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      iconUrl: ApiConfig.buildImageUrl(icon?.toString()),
      imageUrl: ApiConfig.buildImageUrl(img?.toString()),
    );
  }
}
