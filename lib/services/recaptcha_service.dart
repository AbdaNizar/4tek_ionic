class RecaptchaService {
  /// action = 'login', 'register', 'forgot', etc.
  /// Pour l'instant, on renvoie juste un token "fake".
  /// Côté backend, tu dois avoir RECAPTCHA_DISABLED=1 pour accepter ces tokens.
  static Future<String> getToken(String action) async {
    return 'flutter-app-$action-token';
  }
}
