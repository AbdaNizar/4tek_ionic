import '../config/api_config.dart';

class BrandSummary {
  final String id;
  final String name;
  final String slug;
  final String? logoUrl;

  BrandSummary({
    required this.id,
    required this.name,
    required this.slug,
    this.logoUrl,
  });

  factory BrandSummary.fromJson(Map<String, dynamic> json) {
    final logo = json['logoUrl'] ?? json['icon'] ?? json['iconUrl'];

    return BrandSummary(
      id: json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      logoUrl: ApiConfig.buildImageUrl(logo?.toString()),
    );
  }
}
