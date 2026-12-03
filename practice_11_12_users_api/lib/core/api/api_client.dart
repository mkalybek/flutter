import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';

/// The only class that knows http exists. It answers with decoded JSON or
/// throws one of our [ApiException]s; never a Response, never a status code.
class ApiClient {
  ApiClient(
    this._client,
    this._store, {
    this.host = 'jsonplaceholder.typicode.com',
  });

  final http.Client _client;
  final SecureStore _store;
  final String host;

  /// Headers in one place. The token is added here: the repository never sees
  /// it, the screen never sees the header, and it is never logged.
  Future<Map<String, String>> _headers() async => {
    'Accept': 'application/json',
    if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Future<Object?> get(String path) async {
    final uri = Uri.https(host, path);
    final headers = await _headers();
    final r = await _send(() => _client.get(uri, headers: headers));
    _check(r);
    return _decode(r);
  }

  /// POST JSON; jsonplaceholder answers 201 Created.
  Future<Object?> post(String path, Map<String, dynamic> body) async {
    final uri = Uri.https(host, path);
    final headers = await _headers();
    final r = await _send(
      () => _client.post(
        uri,
        headers: {...headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ),
    );
    _check(r);
    if (r.statusCode != 201) {
      throw BadResponseException(
        'POST $path: expected 201, got ${r.statusCode}',
      );
    }
    return _decode(r);
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    final watch = Stopwatch()..start();
    try {
      final r = await call().timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        final path = r.request?.url.path;
        log(
          '${r.request?.method} $path ${r.statusCode} '
          '${watch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
      return r;
    } on SocketException {
      // airplane mode: the OS knows there is no route, this is immediate
      throw const NoConnectionException();
    } on TimeoutException {
      // a Wi-Fi that leads nowhere: packets leave and never come back
      throw const NoConnectionException();
    } on http.ClientException {
      // IOClient wraps socket errors in ClientException
      throw const NoConnectionException();
    }
  }

  /// Status first, body second: a 404 body is `{}` and would "parse".
  void _check(http.Response r) {
    switch (r.statusCode) {
      case 401:
        throw const UnauthorizedException();
      case 404:
        throw const NotFoundException();
      case >= 500:
        throw ServerException(r.statusCode);
    }
  }

  Object? _decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException('not JSON: ${e.message}');
    }
  }
}
