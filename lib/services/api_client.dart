// lib/services/api_client.dart
import 'api_client_stub.dart'
if (dart.library.html) 'api_client_web.dart'
if (dart.library.io) 'api_client_io.dart';

// Laisse Dart inférer le type, ne pas mettre : ApiClient
final apiClient = createApiClient();
