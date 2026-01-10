import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/brand_summary.dart';

class BrandService {
  const BrandService();

  Future<List<BrandSummary>> fetchBrands() async {
    final uri = Uri.parse(ApiConfig.brands);
    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Erreur ${res.statusCode} en récupérant les marques');
    }

    final data = jsonDecode(res.body);

    if (data is List) {
      return data.map((e) => BrandSummary.fromJson(e)).toList();
    } else if (data is Map<String, dynamic> && data['items'] is List) {
      return (data['items'] as List)
          .map((e) => BrandSummary.fromJson(e))
          .toList();
    } else {
      throw Exception('Format de réponse inattendu pour /brands');
    }
  }
}
