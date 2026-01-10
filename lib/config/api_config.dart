class ApiConfig {
  // Base API
  static const String baseUrl = 'http://4tek.tn/v1';

  // Base fichiers (images)
  static const String backendBase = 'http://4tek.tn/v1';

  // Endpoints
  static const String products = '$baseUrl/products';
  static const String categories = '$baseUrl/categories';
  static const String ai = '$baseUrl/ai/chat';

  static const String brands = '$baseUrl/brands';
  static const String subcategories = '$baseUrl/subcategories';

  static String? buildImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    if (path.startsWith('/')) return '$backendBase$path';
    return '$backendBase/$path';
  }
}
