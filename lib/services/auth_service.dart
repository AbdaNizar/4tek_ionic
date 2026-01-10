// lib/services/auth_service.dart
import 'dart:convert';
import './api_client.dart';
import '../auth/auth_manager.dart';

class AuthService {
  static const String basePath = '/v1/auth';

  const AuthService();

  // ===========================
  // LOGIN (email/password)
  // ===========================
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    required String captchaToken, // "mobile" sur mobile, réel token reCAPTCHA sur web
  }) async {
    final res = await apiClient.postPath(
      '$basePath/login',
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
        'captchaToken': captchaToken,
      }),
    );

    print('LOGIN status=${res.statusCode} body=${res.body}');

    final dynamic decoded =
    res.body.isNotEmpty ? jsonDecode(res.body) : null;

    if (res.statusCode != 200) {
      if (decoded is Map<String, dynamic> && decoded['error'] != null) {
        throw Exception(decoded['error']);
      }
      throw Exception('Erreur de connexion (${res.statusCode})');
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Réponse login inattendue: ${res.body}');
    }

    final dynamic userDyn = decoded['user'];
    if (userDyn == null) {
      throw Exception('Réponse login invalide : "user" est null (${res.body})');
    }
    if (userDyn is! Map<String, dynamic>) {
      throw Exception(
        'Réponse login invalide : "user" n\'est pas un objet (${res.body})',
      );
    }

    final user = Map<String, dynamic>.from(userDyn);

    // extraction du token
    final dynamic tokenDyn =
        decoded['accessToken'] ?? decoded['access_token'] ?? decoded['token'];

    String? accessToken;
    if (tokenDyn is String &&
        tokenDyn.isNotEmpty &&
        tokenDyn != '[cookie]') {
      accessToken = tokenDyn;
    }

    // On sauvegarde user + token
    await authManager.setSession(user: user, accessToken: accessToken);

    return user;
  }

  // ===========================
  // REGISTER
  // ===========================
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String address,
    required String captchaToken,
  }) async {
    final res = await apiClient.postPath(
      '$basePath/register',
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'captchaToken': captchaToken,
      }),
    );

    final dynamic decoded =
    res.body.isNotEmpty ? jsonDecode(res.body) : null;

    if (res.statusCode == 201 ||
        (decoded is Map<String, dynamic> && decoded['ok'] == true)) {
      return (decoded ?? const {}) as Map<String, dynamic>;
    }

    if (decoded is Map<String, dynamic> && decoded['error'] != null) {
      throw Exception(decoded['error']);
    }

    throw Exception('Erreur lors de la création du compte');
  }

  // ===========================
  // ME
  // ===========================
  Future<Map<String, dynamic>?> me() async {
    final res = await apiClient.getPath('$basePath/me');

    if (res.statusCode == 401) return null;

    final dynamic decoded =
    res.body.isNotEmpty ? jsonDecode(res.body) : null;

    if (res.statusCode != 200) {
      throw Exception('Erreur /auth/me : ${res.statusCode}');
    }

    if (decoded == null) return null;
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Réponse /auth/me invalide: ${res.body}');
    }

    final user = Map<String, dynamic>.from(decoded);
    // Optionnel : sync local user
    await authManager.updateUser(user);
    return user;
  }

  // ===========================
  // REFRESH
  // ===========================
  Future<bool> refresh() async {
    final res = await apiClient.postPath('$basePath/refresh');
    return res.statusCode == 200;
  }

  // ===========================
  // LOGOUT
  // ===========================
  Future<void> logout() async {
    try {
      await apiClient.postPath('$basePath/logout');
    } finally {
      await authManager.logout();
    }
  }

  // ===========================
  // UPDATE ME
  // ===========================
  Future<Map<String, dynamic>> updateMe({
    String? name,
    String? phone,
    String? address,
    String? avatar,
  }) async {
    final Map<String, dynamic> body = {};
    if (name != null) body['name'] = name.trim();
    if (phone != null) body['phone'] = phone.trim();
    if (address != null) body['address'] = address.trim();
    if (avatar != null) body['avatar'] = avatar.trim();

    final res = await apiClient.patchPath(
      '$basePath/me',
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    final dynamic decoded =
    res.body.isNotEmpty ? jsonDecode(res.body) : null;

    if (res.statusCode != 200) {
      if (decoded is Map<String, dynamic> && decoded['error'] != null) {
        throw Exception(decoded['error']);
      }
      throw Exception('Erreur mise à jour profil (${res.statusCode})');
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Réponse /auth/me invalide: ${res.body}');
    }

    final user = Map<String, dynamic>.from(decoded);
    await authManager.updateUser(user);
    return user;
  }

  // ===========================
  // FORGOT PASSWORD
  // ===========================
  Future<Map<String, dynamic>> forgotPassword({
    required String email,
    required String captchaToken,
  }) async {
    final res = await apiClient.postPath(
      '$basePath/forgot/password',
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'captchaToken': captchaToken,
      }),
    );

    final dynamic decoded =
    res.body.isNotEmpty ? jsonDecode(res.body) : null;

    if (res.statusCode >= 400) {
      if (decoded is Map<String, dynamic> && decoded['error'] != null) {
        throw Exception(decoded['error']);
      }
      throw Exception('Erreur serveur');
    }

    return (decoded ?? const {}) as Map<String, dynamic>;
  }

  // ===========================
  // RESET PASSWORD
  // ===========================
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    final res = await apiClient.postPath(
      '$basePath/reset',
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'token': token,
        'password': newPassword,
      }),
    );

    final dynamic decoded =
    res.body.isNotEmpty ? jsonDecode(res.body) : null;

    if (res.statusCode >= 400 ||
        !(decoded is Map<String, dynamic> && decoded['ok'] == true)) {
      if (decoded is Map<String, dynamic> && decoded['error'] != null) {
        throw Exception(decoded['error']);
      }
      throw Exception('Impossible de changer le mot de passe');
    }
  }

  Future<Map<String, dynamic>> loginWithGoogleIdToken(String idToken) async {
    final res = await apiClient.postPath(
      '$basePath/google/mobile-login',
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'idToken': idToken}),
    );

    if (res.statusCode != 200) {
      try {
        final err = jsonDecode(res.body);
        throw Exception(err['error'] ?? 'Erreur login Google mobile');
      } catch (_) {
        throw Exception('Erreur login Google mobile (${res.statusCode})');
      }
    }

    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final user = json['user'] as Map<String, dynamic>?;
    final token = json['token'] as String?;

    if (user == null || token == null) {
      throw Exception('Réponse invalide du serveur');
    }

    // 🔐 On sauvegarde user + token dans AuthManager (SharedPreferences)
    await authManager.setSession(user: user, accessToken: token);

    return user;
  }
}
