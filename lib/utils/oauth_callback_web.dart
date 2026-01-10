// lib/utils/oauth_callback_web.dart

import 'dart:convert';
import 'dart:html' as html;


class OAuthCallbackHandler {
  static Future<void> handleInitialUrl() async {
    final hash = html.window.location.hash;
    if (hash.isEmpty || !hash.startsWith('#data=')) return;

    final encoded = hash.substring('#data='.length);

    try {
      // base64url -> base64 normal
      String norm = encoded.replaceAll('-', '+').replaceAll('_', '/');
      while (norm.length % 4 != 0) {
        norm += '=';
      }

      final bytes = base64.decode(norm);
      final jsonStr = utf8.decode(bytes);
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;

      final user = data['user'];
      if (user is Map<String, dynamic>) {
       //  await authManager.setUser(user);
       // await authManager.setSession(user: user, accessToken: accessToken);
      }

      // 🔹 Nettoyer l’URL (supprimer #data=...)
      final loc = html.window.location;
      final path = loc.pathname ?? '';
      final query = loc.search ?? '';
      final cleanUrl = '$path$query';

      html.window.history.replaceState(null, '', cleanUrl);
    } catch (e) {
      print('OAuth hash parse error: $e');
    }
  }
}
