// lib/services/contact_service.dart
import 'dart:convert';
import 'api_client.dart';

class ContactService {
  static const String base = '/v1/contact';

  const ContactService();

  Future<void> sendContact({
    required String fullName,
    required String email,
    required String phone,
    required String message,
  }) async {
    final body = jsonEncode({
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'message': message,
    });

    final res = await apiClient.postPath(
      base,
      headers: {
        'Content-Type': 'application/json',
      },
      body: body,
    );

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return;
    }

    try {
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final msg = json['error'] ?? 'Erreur serveur (${res.statusCode})';
      throw Exception(msg);
    } catch (_) {
      throw Exception('Erreur serveur (${res.statusCode})');
    }
  }
}
