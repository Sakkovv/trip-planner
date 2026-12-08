import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(
    this._client, {
    required this.host,
    required this._secureStore,
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client _client;
  final String host;
  final SecureStore _secureStore;
  final Duration timeout;

  Future<dynamic> get(String path, {Map<String, String>? queryParameters}) =>
      _send('GET', path, queryParameters: queryParameters);

  Future<dynamic> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<void> delete(String path) async {
    await _send('DELETE', path, expectBody: false);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? queryParameters,
    Object? body,
    bool expectBody = true,
  }) async {
    final uri = Uri.https(host, path, queryParameters);
    final token = await _secureStore.readToken();
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };

    final sw = Stopwatch()..start();
    try {
      final encoded = body != null ? jsonEncode(body) : null;
      final response = switch (method) {
        'GET' => await _client.get(uri, headers: headers).timeout(timeout),
        'POST' =>
          await _client
              .post(uri, headers: headers, body: encoded)
              .timeout(timeout),
        'PUT' =>
          await _client
              .put(uri, headers: headers, body: encoded)
              .timeout(timeout),
        'DELETE' =>
          await _client.delete(uri, headers: headers).timeout(timeout),
        _ => throw UnsupportedError('Unsupported method: $method'),
      };

      sw.stop();
      if (kDebugMode) {
        log(
          '$method ${uri.path} -> ${response.statusCode} (${sw.elapsedMilliseconds}ms)',
          name: 'api',
        );
      }

      _checkStatus(response.statusCode);
      if (!expectBody || response.body.isEmpty) return null;
      return _decode(response.body);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException('Превышено время ожидания ответа');
    } on http.ClientException catch (e) {
      throw NoConnectionException(e.message);
    }
  }

  void _checkStatus(int code) {
    if (code >= 200 && code < 300) return;
    if (code == 401) throw const UnauthorizedException();
    if (code == 404) throw const NotFoundException();
    if (code >= 400 && code < 500) throw ClientException(code);
    throw ServerException(code);
  }

  dynamic _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException catch (e) {
      throw BadResponseException('Некорректный JSON: ${e.message}');
    }
  }
}
