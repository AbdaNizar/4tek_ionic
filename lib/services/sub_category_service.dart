import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/sub_category_summary.dart';

class SubCategoryService {
  const SubCategoryService();

  /// Sous-catégories d’une catégorie
  Future<List<SubCategorySummary>> fetchByCategory(String categoryId) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/subcategories/by-category/$categoryId');

    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception(
          'Erreur ${res.statusCode} en récupérant les sous-catégories');
    }

    final data = jsonDecode(res.body);

    if (data is List) {
      return data
          .map((e) => SubCategorySummary.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Format inattendu pour /sub-categories/by-category');
    }
  }
}
