// lib/services/cart_service.dart
import 'dart:convert';

import './api_client.dart';
import '../models/cart_item.dart';

class CartService {
  static const String basePath = '/v1/cart';

  const CartService();

  /// GET /v1/cart
  Future<List<CartItem>> getMyCart() async {
    final res = await apiClient.getPath(basePath);

    if (res.statusCode != 200) {
      throw Exception('Erreur lors du chargement du panier (${res.statusCode})');
    }

    final decoded = res.body.isNotEmpty ? jsonDecode(res.body) : null;
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Réponse /v1/cart inattendue: ${res.body}');
    }

    final items = decoded['items'] as List<dynamic>? ?? [];
    return items
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// PUT /v1/cart  { items: [...] }
  Future<List<CartItem>> replaceCart(List<CartItem> items) async {
    final res = await apiClient.putPath(
      basePath,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'items': items.map((e) => e.toJson()).toList(),
      }),
    );

    if (res.statusCode != 200) {
      throw Exception('Erreur mise à jour panier (${res.statusCode})');
    }

    final decoded = res.body.isNotEmpty ? jsonDecode(res.body) : null;
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Réponse /v1/cart inattendue: ${res.body}');
    }

    final list = decoded['items'] as List<dynamic>? ?? [];
    return list
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
