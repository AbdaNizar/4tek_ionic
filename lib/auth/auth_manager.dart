// lib/auth/auth_manager.dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthManager extends ChangeNotifier {
  static const _userKey = 'auth_user_json';
  static const _tokenKey = 'auth_access_token';

  Map<String, dynamic>? _user;
  String? _accessToken;

  Map<String, dynamic>? get user => _user;
  String? get accessToken => _accessToken;

  bool get isLoggedIn => _user != null && _accessToken != null && _accessToken!.isNotEmpty;

  AuthManager();

  /// À appeler AU DEMARRAGE de l’app (dans main.dart, avant runApp)
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    final token = prefs.getString(_tokenKey);

    if (userJson != null) {
      try {
        final decoded = jsonDecode(userJson);
        if (decoded is Map<String, dynamic>) {
          _user = decoded;
        }
      } catch (_) {
        // ignore parse error
      }
    }

    if (token != null && token.isNotEmpty) {
      _accessToken = token;
    }

    debugPrint(
      'AuthManager.init → user=${_user != null}, token=${_accessToken != null}',
    );

    notifyListeners();
  }

  /// Enregistre user + token (login/password, login Google, etc.)
  ///
  /// ⚠️ Si accessToken == null, on NE TOUCHE PAS au token existant.
  Future<void> setSession({
    required Map<String, dynamic> user,
    String? accessToken,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    _user = user;
    await prefs.setString(_userKey, jsonEncode(user));

    // On ne garde QUE les vrais tokens non vides et ≠ '[cookie]'
    if (accessToken != null &&
        accessToken.isNotEmpty &&
        accessToken != '[cookie]') {
      _accessToken = accessToken;
      await prefs.setString(_tokenKey, accessToken);
    }

    debugPrint(
      'AuthManager.setSession → user=${_user != null}, token=$_accessToken',
    );

    notifyListeners();
  }

  /// Met à jour seulement le user (profil, /auth/me, etc.)
  Future<void> updateUser(Map<String, dynamic> user) async {
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    _user = null;
    _accessToken = null;
    await prefs.remove(_userKey);
    await prefs.remove(_tokenKey);

    debugPrint('AuthManager.logout → session cleared');

    notifyListeners();
  }
}

/// Singleton global utilisé PARTOUT (services + UI)
final authManager = AuthManager();
