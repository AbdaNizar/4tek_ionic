import 'dart:convert';
import './api_client.dart';

class AiChatService {
  const AiChatService();

  Future<String> sendMessages(List<Map<String, String>> messages) async {
    final res = await apiClient.postPath(
      '/v1/ai/chat',
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'messages': messages}),
    );

    print('AI CHAT status=${res.statusCode} body=${res.body}');

    if (res.statusCode != 200) {
      try {
        final decoded = jsonDecode(res.body);
        throw Exception(decoded['error'] ?? 'Erreur AI (${res.statusCode})');
      } catch (e) {
        throw Exception('Erreur AI: ${res.body}');
      }
    }

    final decoded = jsonDecode(res.body);
    return (decoded['text'] ?? '').toString();
  }
}
