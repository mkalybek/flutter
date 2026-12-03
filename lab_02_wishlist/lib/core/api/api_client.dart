import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/core/storage/secure_store.dart';

/// The only class that talks HTTP (R5). Every failure leaves it as an
/// [ApiException]; repositories and screens never see http types.
class ApiClient {
  ApiClient(this._client, {required this.host, this.store});

  final http.Client _client;
  final String host;
  final SecureStore? store;

  static const timeout = Duration(seconds: 10);

  Future<Object?> get(String path, [Map<String, String>? query]) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, Object body) =>
      _send('POST', path, body: body, expect: const [201, 200]);

  Future<Object?> put(String path, Object body) =>
      _send('PUT', path, body: body);

  Future<Object?> delete(String path) =>
      _send('DELETE', path, expect: const [200, 204]);

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    List<int> expect = const [200],
  }) async {
    final request = http.Request(method, Uri.https(host, path, query));
    // R9: the token is added here and nowhere else.
    final token = await store?.readToken();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final watch = Stopwatch()..start();
    final http.Response response;
    try {
      // One timeout around headers AND body.
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    // R11: debug only, and never the headers (the token is in them).
    if (kDebugMode) {
      log(
        '$method $path ${response.statusCode} ${watch.elapsedMilliseconds}ms',
        name: 'api',
      );
    }
    _check(response);
    if (!expect.contains(response.statusCode)) {
      throw BadResponseException(
        '$method $path: expected $expect, got ${response.statusCode}',
      );
    }
    return _decode(response);
  }

  void _check(http.Response response) {
    final code = response.statusCode;
    if (code >= 200 && code < 300) return;
    throw switch (code) {
      401 => const UnauthorizedException(),
      404 => NotFoundException('${response.request?.url.path}'),
      >= 500 => ServerException(code),
      _ => ClientErrorException(code, _serverMessage(response)),
    };
  }

  // dummyjson answers errors as {"message": "..."}; anything else -> generic.
  String _serverMessage(http.Response response) {
    try {
      final json = jsonDecode(response.body);
      if (json is Map && json['message'] is String) {
        return json['message'] as String;
      }
    } on FormatException {
      // not JSON: fall through to the generic text
    }
    return 'Request rejected (${response.statusCode})';
  }

  Object? _decode(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw const BadResponseException('body is not JSON');
    }
  }
}
