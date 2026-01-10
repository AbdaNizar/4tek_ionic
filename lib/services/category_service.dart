import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/category_summary.dart';

class CategoryService {
  const CategoryService();

  Future<List<CategorySummary>> fetchCategories() async {
    final uri = Uri.parse(ApiConfig.categories);
    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Erreur ${res.statusCode} en récupérant les catégories');
    }

    final data = jsonDecode(res.body);

    if (data is List) {
      return data.map((e) => CategorySummary.fromJson(e)).toList();
    } else if (data is Map<String, dynamic> && data['items'] is List) {
      return (data['items'] as List)
          .map((e) => CategorySummary.fromJson(e))
          .toList();
    } else {
      throw Exception('Format de réponse inattendu pour /categories');
    }
  }

  /// "Populaires" = pour l’instant on prend les premières actives
  Future<List<CategorySummary>> fetchPopularCategories({int limit = 6}) async {
    final all = await fetchCategories();
    final active = all; // tu peux filtrer ici si tu as isActive
    return active.take(limit).toList();
  }
}
