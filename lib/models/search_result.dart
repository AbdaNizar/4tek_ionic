import '../config/api_config.dart';

class SearchResult {
  final String id;
  final String name;
  final String? imageUrl;
  final double price;

  SearchResult({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.price,
  });

  factory SearchResult.fromJson(dynamic json) {
    String? rawImage = json['imageUrl']?.toString();


    return SearchResult(
      id: json['_id'],
      name: json['name'],
      imageUrl: ApiConfig.buildImageUrl(rawImage.toString()),

      price: (json['price'] as num).toDouble(),
    );
  }


}
