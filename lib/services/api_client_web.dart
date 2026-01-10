// lib/services/api_client_web.dart
import 'dart:convert';
import 'dart:html' as html;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/browser_client.dart';

import '../auth/auth_manager.dart';
import 'api_client_stub.dart';

class WebApiClient extends ApiClient {
  static String get baseUrl => kDebugMode
      ? 'http://4tek.tn' // DEV
      : 'https://4tek.tn'; // PROD

  final BrowserClient _inner = BrowserClient()..withCredentials = true;

  Uri _resolve(String path) {
    final String root = baseUrl;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Uri.parse(path);
    }
    if (!path.startsWith('/')) path = '/$path';
    return Uri.parse('$root$path');
  }

  String? _getCsrfToken() {
    final cookies = html.document.cookie ?? '';
    final match = RegExp(r'(?:^|; )csrf_token=([^;]+)').firstMatch(cookies);
    if (match == null) return null;
    return Uri.decodeComponent(match.group(1)!);
  }

  Map<String, String> _withCommonHeaders(
      String method, Map<String, String>? headers) {
    final h = <String, String>{};
    if (headers != null) h.addAll(headers);

    // Client web
    h.putIfAbsent('x-4tek-client', () => 'web');

    // Si tu veux aussi envoyer le token sur web
    final token = authManager.accessToken;
    if (token != null &&
        token.isNotEmpty &&
        !h.containsKey('Authorization')) {
      h['Authorization'] = 'Bearer $token';
    }

    final unsafe =
        method == 'POST' || method == 'PUT' || method == 'PATCH' || method == 'DELETE';

    if (unsafe) {
      final csrf = _getCsrfToken();
      if (csrf != null && !h.containsKey('X-CSRF-Token')) {
        h['X-CSRF-Token'] = csrf;
      }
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

ApiClient createApiClient() => WebApiClient();
