class ProductDetail {
  final String id;
  final String name;
  final String? description;
  final double price;
  final double? oldPrice;
  final String currency;
  final bool isNew;
  final bool isActive;
  final int stock;
  final String? imageUrl;
  final List<String> gallery;
  final double ratingAvg;
  final int ratingCount;

  ProductDetail({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    this.oldPrice,
    required this.currency,
    required this.isNew,
    required this.isActive,
    required this.stock,
    this.imageUrl,
    required this.gallery,
    required this.ratingAvg,
    required this.ratingCount,
  });

  factory ProductDetail.fromJson(Map<String, dynamic> json) {
    String? fullImage;
    if (json['imageUrl'] is String && (json['imageUrl'] as String).isNotEmpty) {
      final raw = json['imageUrl'] as String;
      fullImage = raw.startsWith('http')
          ? raw
          : 'http://4tek.tn/v1${raw.startsWith('/') ? raw : '/$raw'}';
    }

    final List<String> gal = (json['gallery'] as List<dynamic>?)
        ?.map((e) => e as String)
        .map((p) => p.startsWith('http')
        ? p
        : 'http://4tek.tn/v1${p.startsWith('/') ? p : '/$p'}')
        .toList() ??
        [];

    return ProductDetail(
      id: json['_id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'],
      price: (json['price'] as num?)?.toDouble() ?? 0,
      oldPrice: (json['oldPrice'] as num?)?.toDouble(),
      currency: (json['currency'] as String?) ?? 'TND',
      isNew: json['isNew'] == true,
      isActive: json['isActive'] != false,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      imageUrl: fullImage,
      gallery: gal,
      ratingAvg: (json['ratingAvg'] as num?)?.toDouble() ?? 0,
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
    );
  }
}
