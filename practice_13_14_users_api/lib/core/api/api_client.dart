import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:users_api/core/api/api_exception.dart';

/// The only class that talks HTTP. Turns every failure into an [ApiException].
class ApiClient {
  // The client arrives from outside so tests can pass a MockClient.
  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com'});

  final http.Client _client;
  final String host;

  static const _timeout = Duration(seconds: 10);

  Future<Object?> get(String path) => _send('GET', path);

  Future<Object?> post(String path, Object body) =>
      _send('POST', path, body: body);

  Future<Object?> _send(String method, String path, {Object? body}) async {
    final request = http.Request(method, Uri.https(host, path));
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
          .timeout(_timeout);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
    if (kDebugMode) {
      log(
        '$method $path ${response.statusCode} ${watch.elapsedMilliseconds}ms',
        name: 'api',
      );
    }
    _check(response);
    return _decode(response);
  }

  void _check(http.Response response) {
    final code = response.statusCode;
    if (code >= 200 && code < 300) return;
    throw switch (code) {
      401 => const UnauthorizedException(),
      404 => NotFoundException('${response.request?.url.path}'),
      >= 500 => ServerException(code),
      _ => ClientErrorException(code),
    };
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
