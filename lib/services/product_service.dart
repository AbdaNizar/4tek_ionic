// lib/services/product_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/product_detail.dart';
import '../models/product_summary.dart';

class ProductService {
  const ProductService();

  Future<List<ProductSummary>> fetchAllProducts() async {
    final uri = Uri.parse(ApiConfig.products);

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Erreur ${res.statusCode} en récupérant les produits');
    }

    final data = jsonDecode(res.body);

    if (data is List) {
      return data.map((e) => ProductSummary.fromJson(e)).toList();
    } else if (data is Map<String, dynamic> && data['items'] is List) {
      return (data['items'] as List)
          .map((e) => ProductSummary.fromJson(e))
          .toList();
    } else {
      throw Exception('Format de réponse inattendu pour /products');
    }
  }

  Future<List<ProductSummary>> fetchBestDeals() async {
    final all = await fetchAllProducts();

    all.sort((a, b) {
      final discountA = (a.oldPrice ?? a.price) - a.price;
      final discountB = (b.oldPrice ?? b.price) - b.price;
      return discountB.compareTo(discountA);
    });

    return all.take(10).toList();
  }

  Future<List<ProductSummary>> fetchNewArrivals() async {
    final all = await fetchAllProducts();
    final news = all.where((p) => p.isNew).toList();
    return news.take(10).toList();
  }

  Future<ProductDetail> fetchProductById(String id) async {
    final uri = Uri.parse('${ApiConfig.products}/$id');

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception('Produit introuvable (${res.statusCode})');
    }

    final json = jsonDecode(res.body) as Map<String, dynamic>;
    return ProductDetail.fromJson(json);
  }

  Future<List<ProductSummary>> searchProducts(String query) async {
    final q = query.trim();
    if (q.isEmpty) return [];

    final uri = Uri.parse(
      '${ApiConfig.products}?q=${Uri.encodeQueryComponent(q)}',
    );

    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception(
          'Erreur ${res.statusCode} lors de la recherche produits');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final items = data['items'] as List<dynamic>? ?? [];

    return items
        .map((e) => ProductSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ---------------------------------------------------------------------------
  // 🔥 NOUVEAU : pagination par sous-catégorie + marques filtrables
  // ---------------------------------------------------------------------------

  Future<PagedProducts> fetchBySubCategoryPaged(
      String subId, {
        int page = 1,
        int limit = 12,
        String sort = '-createdAt',
        String? brandId, double? maxPrice, double? minPrice,
      }) async {
    final query = <String, String>{
      'subCat': subId,
      'page': page.toString(),
      'limit': limit.toString(),
      'sort': sort,
      'active': 'true',
    };
    if (brandId != null && brandId.isNotEmpty) {
      query['bran'] = brandId;
    }

    final uri = Uri.parse(ApiConfig.products).replace(queryParameters: query);

    final res = await http.get(uri);
    if (res.statusCode != 200) {
      throw Exception(
          'Erreur ${res.statusCode} en récupérant les produits de la sous-catégorie');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final rawItems = (data['items'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>();

    final products =
    rawItems.map((e) => ProductSummary.fromJson(e)).toList();

    // Construire la liste de marques uniquement à partir des produits retournés
    final brandMap = <String, BrandFilterItem>{};
    for (final raw in rawItems) {
      final b = raw['brand'];
      if (b is Map<String, dynamic>) {
        final id = b['_id']?.toString();
        if (id == null) continue;
        final isActive = b['isActive'] != false;
        if (!isActive) continue;

        brandMap.putIfAbsent(
          id,
              () => BrandFilterItem(
            id: id,
            name: b['name']?.toString() ?? 'Sans marque',
            iconUrl:
            ApiConfig.buildImageUrl(b['iconUrl'] as String? ?? ''),
          ),
        );
      }
    }

    final total = (data['total'] ?? products.length) as int;
    final pageNum = (data['page'] ?? page) as int;
    final limitNum = (data['limit'] ?? limit) as int;

    final brands = brandMap.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return PagedProducts(
      items: products,
      total: total,
      page: pageNum,
      limit: limitNum,
      brands: brands,
    );
  }
}

// Modèle pour un item de marque dans les filtres
class BrandFilterItem {
  final String id;
  final String name;
  final String? iconUrl;

  BrandFilterItem({
    required this.id,
    required this.name,
    this.iconUrl,
  });
}

// Réponse paginée
class PagedProducts {
  final List<ProductSummary> items;
  final int total;
  final int page;
  final int limit;
  final List<BrandFilterItem> brands;

  PagedProducts({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.brands,
  });

  int get totalPages =>
      total == 0 ? 1 : ((total + limit - 1) / limit).floor();
}
