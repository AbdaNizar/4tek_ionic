import 'package:flutter/foundation.dart';
import '../services/ai_chat_service.dart';

class AiChatController extends ChangeNotifier {
  final AiChatService service;

  AiChatController({required this.service}) {
    _messages.add({
      "role": "assistant",
      "content": "Salut 👋 Je suis l’assistant 4tek. Comment je peux t’aider ?"
    });
  }

  final List<Map<String, String>> _messages = [];
  bool _loading = false;

  List<Map<String, String>> get messages => List.unmodifiable(_messages);
  bool get loading => _loading;

  Future<void> send(String text) async {
    final t = text.trim();
    if (t.isEmpty || _loading) return;

    _messages.add({"role": "user", "content": t});
    _loading = true;
    notifyListeners();

    try {
      final reply = await service.sendMessages(_messages);
      _messages.add({"role": "assistant", "content": reply});
    } catch (e) {
      _messages.add({
        "role": "assistant",
        "content": "Désolé, erreur IA: $e",
      });
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clear() {
    _messages.clear();
    _messages.add({
      "role": "assistant",
      "content": "Salut 👋 Je suis l’assistant 4tek. Comment je peux t’aider ?"
    });
    notifyListeners();
  }
}
