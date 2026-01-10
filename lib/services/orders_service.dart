import 'dart:convert';
import 'dart:typed_data';

import './api_client.dart';
import '../models/order_summary.dart';

class OrdersPageResult {
  final List<OrderSummary> items;
  final int total;
  final int page;
  final int pageSize;

  OrdersPageResult({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory OrdersPageResult.fromJson(Map<String, dynamic> json) {
    final List<dynamic> itemsDyn = json['items'] as List<dynamic>? ?? const [];
    final items = itemsDyn
        .whereType<Map<String, dynamic>>()
        .map((m) => OrderSummary.fromJson(m))
        .toList();

    return OrdersPageResult(
      items: items,
      total: (json['total'] as num?)?.toInt() ?? items.length,
      page: (json['page'] as num?)?.toInt() ?? 1,
      pageSize: (json['pageSize'] as num?)?.toInt() ?? items.length,
    );
  }
}

class OrdersService {
  static const String base = '/v1/orders';
  const OrdersService();

  /// Création de commande
  Future<Map<String, dynamic>> createOrder({
    required List<Map<String, dynamic>> items,
    String? note,
  }) async {
    final res = await apiClient.postPath(
      base,
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'items': items,
        'note': note,
      }),
    );

    final dynamic decoded =
    res.body.isNotEmpty ? jsonDecode(res.body) : null;

    if (res.statusCode != 201) {
      if (decoded is Map<String, dynamic> && decoded['error'] != null) {
        throw Exception(decoded['error']);
      }
      throw Exception('Erreur commande (${res.statusCode})');
    }

    return Map<String, dynamic>.from(decoded as Map);
  }

  /// 🔹 /v1/orders/me — liste paginée des commandes de l’utilisateur connecté
  Future<OrdersPageResult> mine({
    int page = 1,
    int pageSize = 20,
    String? status,
    DateTime? from,
    DateTime? to,
  }) async {
    final params = <String, String>{};
    params['page'] = page.toString();
    params['pageSize'] = pageSize.toString();
    if (status != null && status.isNotEmpty) {
      params['status'] = status;
    }
    if (from != null) {
      params['from'] = from.toIso8601String();
    }
    if (to != null) {
      params['to'] = to.toIso8601String();
    }

    final query = params.entries
        .map((e) =>
    '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');

    final path = query.isEmpty ? '$base/me' : '$base/me?$query';

    final res = await apiClient.getPath(
      path,
    );

    final dynamic decoded =
    res.body.isNotEmpty ? jsonDecode(res.body) : null;

    if (res.statusCode != 200) {
      if (decoded is Map<String, dynamic> && decoded['error'] != null) {
        throw Exception(decoded['error']);
      }
      throw Exception('Erreur chargement commandes (${res.statusCode})');
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Réponse /v1/orders/me inattendue: ${res.body}');
    }
    return OrdersPageResult.fromJson(decoded);
  }

  /// 🔹 Télécharge la facture PDF d'une commande
  ///     GET /v1/orders/:id/invoice.pdf
  Future<Uint8List> downloadInvoicePdf(String orderId) async {
    final res = await apiClient.getPath(
      '$base/$orderId/invoice.pdf',
      headers: {
        'Accept': 'application/pdf',
      },
    );

    if (res.statusCode != 200) {
      // On essaie de lire une éventuelle erreur JSON, sinon message générique
      try {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic> && decoded['error'] != null) {
          throw Exception(decoded['error']);
        }
      } catch (_) {
        // ignore erreur de JSON, on passe au message générique
      }
      throw Exception('Erreur téléchargement facture (${res.statusCode})');
    }

    // ✅ ici on retourne les bytes du PDF
    return res.bodyBytes;
  }
}
