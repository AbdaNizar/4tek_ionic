// lib/services/api_client_stub.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

abstract class ApiClient extends http.BaseClient {
  Future<http.Response> getPath(String path, {Map<String, String>? headers});
  Future<http.Response> postPath(String path,
      {Map<String, String>? headers, Object? body, Encoding? encoding});
  Future<http.Response> patchPath(String path,
      {Map<String, String>? headers, Object? body, Encoding? encoding});
  Future<http.Response> putPath(String path,
      {Map<String, String>? headers, Object? body, Encoding? encoding});
  Future<http.Response> deletePath(String path,
      {Map<String, String>? headers, Object? body, Encoding? encoding});
}

// utilisé seulement si ni web ni io ne sont dispo (théorique)
ApiClient createApiClient() =>
    throw UnimplementedError('createApiClient() non implémenté');
