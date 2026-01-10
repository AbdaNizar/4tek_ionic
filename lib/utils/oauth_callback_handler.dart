// lib/oauth/oauth_web_handler.dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import '../auth/auth_manager.dart';

Future<void> handleOAuthWebIfNeeded() async {
  // On ne fait ça que sur WEB
  if (!kIsWeb) return;

  final uri = Uri.base; // ex: http://localhost:58701/#data=eyJ0b2...
  final hash = uri.fragment; // tout ce qui est après #

  if (!hash.startsWith('data=')) {
    // Pas un callback OAuth → rien à faire
    return;
  }

  try {
    final encoded = hash.substring('data='.length);

    // base64 URL-safe → base64 normal
    String norm = encoded.replaceAll('-', '+').replaceAll('_', '/');
    while (norm.length % 4 != 0) {
      norm += '=';
    }

    final bytes = base64.decode(norm);
    final jsonStr = utf8.decode(bytes);
    final data = jsonDecode(jsonStr) as Map<String, dynamic>;

    // data = { token: "...", user: {...} }
    final dynamic userDyn = data['user'];
    final dynamic tokenDyn =
        data['accessToken'] ?? data['access_token'] ?? data['token'];

    Map<String, dynamic>? user;
    if (userDyn is Map<String, dynamic>) {
      user = Map<String, dynamic>.from(userDyn);
    }

    String? accessToken;
    if (tokenDyn is String &&
        tokenDyn.isNotEmpty &&
        tokenDyn != '[cookie]') {
      // sur web, souvent le backend renvoie "[cookie]" -> à ignorer
      accessToken = tokenDyn;
    }

    if (user != null) {
      await authManager.setSession(
        user: user,
        accessToken: accessToken,
      );
    }
  } catch (e) {
    debugPrint('Erreur parse OAuth web hash: $e');
  }
}
