// lib/services/rating_service.dart
import 'dart:convert';

import './api_client.dart';
import '../models/product_rating.dart';

class RatingService {
  static const String basePath = '/v1/ratings';

  const RatingService();

  /// GET /v1/ratings/product/:productId
  Future<List<ProductRating>> listByProduct(String productId) async {
    final res = await apiClient.getPath('$basePath/product/$productId');

    if (res.statusCode != 200) {
      throw Exception('Erreur chargement avis (${res.statusCode})');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>? ?? []);
    return items
        .map((e) => ProductRating.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// POST /v1/ratings  { productId, stars, comment }
  Future<void> createOrUpdate({
    required String productId,
    required int stars,
    String? comment,
  }) async {
    final res = await apiClient.postPath(
      basePath,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'productId': productId,
        'stars': stars,
        'comment': comment ?? '',
      }),
    );

    if (res.statusCode != 201) {
      final data = jsonDecode(res.body);
      throw Exception(data['error'] ?? 'Impossible d’envoyer l’avis');
    }
  }
}
