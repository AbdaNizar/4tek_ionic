import 'dart:convert';
import 'package:http/http.dart' as http;

import './api_client.dart';

class NotificationsService {
  static const String basePath = '/v1/notifications';

  const NotificationsService();

  Future<List<Map<String, dynamic>>> fetchMyReady() async {
    final http.Response res = await apiClient.getPath('$basePath/mine');

    if (res.statusCode == 401) {
      // non connecté
      return [];
    }

    if (res.statusCode != 200) {
      throw Exception('Erreur notifications (${res.statusCode})');
    }

    final dynamic decoded =
    res.body.isNotEmpty ? jsonDecode(res.body) : null;

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Réponse notifications invalide: ${res.body}');
    }

    final items = decoded['items'];
    if (items is! List) return [];

    return items
        .whereType<Map<String, dynamic>>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
