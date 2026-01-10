// lib/models/paged_products_result.dart
import 'product_summary.dart';

class PagedProductsResult {
  final List<ProductSummary> items;
  final int total;
  final int page;
  final int limit;

  PagedProductsResult({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
  });

  int get totalPages {
    if (limit <= 0) return 1;
    final d = total ~/ limit;
    final r = total % limit;
    return r == 0 ? d : d + 1;
  }

  factory PagedProductsResult.fromJson(Map<String, dynamic> json) {
    final list = (json['items'] as List<dynamic>? ?? [])
        .map((e) => ProductSummary.fromJson(e as Map<String, dynamic>))
        .toList();
    return PagedProductsResult(
      items: list,
      total: (json['total'] ?? list.length) as int,
      page: json['page'] is int ? json['page'] as int : 1,
      limit: json['limit'] is int ? json['limit'] as int : list.length,
    );
  }
}
