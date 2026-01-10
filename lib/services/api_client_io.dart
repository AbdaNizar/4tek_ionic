// lib/services/api_client_io.dart
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';

import '../auth/auth_manager.dart';
import 'api_client_stub.dart';

class IoApiClient extends ApiClient {
  static String get baseUrl => kDebugMode
      ? 'https://4tek.tn'
      : 'https://4tek.tn';

  final Client _inner = Client();

  Uri _resolve(String path) {
    final String root = baseUrl;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Uri.parse(path);
    }
    if (!path.startsWith('/')) path = '/$path';
    return Uri.parse('$root$path');
  }

  Map<String, String> _withCommonHeaders(
      String method, Map<String, String>? headers) {
    final h = <String, String>{};
    if (headers != null) h.addAll(headers);

    // Pour informer le backend : client mobile
    h['x-4tek-client'] = 'mobile';

    final token = authManager.accessToken;
    print(token);
    if (token != null &&
        token.isNotEmpty &&
        !h.containsKey('Authorization')) {
      h['Authorization'] = 'Bearer $token';
    }

    return h;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final newHeaders =
    _withCommonHeaders(request.method.toUpperCase(), request.headers);
    request.headers
      ..clear()
      ..addAll(newHeaders);

    return _inner.send(request);
  }

  @override
  Future<http.Response> getPath(String path,
      {Map<String, String>? headers}) {
    final uri = _resolve(path);
    final h = _withCommonHeaders('GET', headers);
    return _inner.get(uri, headers: h);
  }

  @override
  Future<http.Response> postPath(String path,
      {Map<String, String>? headers, Object? body, Encoding? encoding}) {
    final uri = _resolve(path);
    final h = _withCommonHeaders('POST', headers);
    return _inner.post(uri, headers: h, body: body, encoding: encoding);
  }

  @override
  Future<http.Response> patchPath(String path,
      {Map<String, String>? headers, Object? body, Encoding? encoding}) {
    final uri = _resolve(path);
    final h = _withCommonHeaders('PATCH', headers);
    return _inner.patch(uri, headers: h, body: body, encoding: encoding);
  }

  @override
  Future<http.Response> putPath(String path,
      {Map<String, String>? headers, Object? body, Encoding? encoding}) {
    final uri = _resolve(path);
    final h = _withCommonHeaders('PUT', headers);
    return _inner.put(uri, headers: h, body: body, encoding: encoding);
  }

  @override
  Future<http.Response> deletePath(String path,
      {Map<String, String>? headers, Object? body, Encoding? encoding}) {
    final uri = _resolve(path);
    final h = _withCommonHeaders('DELETE', headers);
    return _inner.delete(uri, headers: h, body: body, encoding: encoding);
  }
}

ApiClient createApiClient() => IoApiClient();
