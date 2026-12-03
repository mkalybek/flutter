import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/core/storage/secure_store.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_cache.dart';

import '../../fixtures/user1_json.dart';

/// A repository whose "server" is the handler. The MockClient is why ApiClient
/// takes an http.Client in its constructor. getById never touches the cache,
/// so the cache's directory function is never called (no disk in a unit test).
UserRepository repoAnswering(MockClientHandler handler) => HttpUserRepository(
  ApiClient(MockClient(handler), const SecureStore()),
  UsersCache(() => throw StateError('a unit test does not touch the disk')),
);

void main() {
  // The in-memory store replaces the Keychain / Keystore plugin.
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  group('HttpUserRepository maps failures', () {
    test('404 -> NotFoundException', () {
      final repo = repoAnswering(
        (_) async => http.Response('{"error":"gone"}', 404),
      );

      expect(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException', () {
      final repo = repoAnswering((_) async => http.Response('', 500));

      expect(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException -> NoConnectionException', () {
      final repo = repoAnswering((_) => throw const SocketException('down'));

      expect(repo.getById(1), throwsA(isA<NoConnectionException>()));
    });

    // The server broke the contract: the repository says so with our own
    // exception, the screen shows the generic error instead of crashing.
    test('"lat" as a number -> BadResponseException, not a crash', () {
      final json = jsonDecode(user1Json) as Map<String, dynamic>;
      (json['address'] as Map<String, dynamic>)['geo'] = {
        'lat': -37.3159,
        'lng': '81.1496',
      };
      final repo = repoAnswering(
        (_) async => http.Response(jsonEncode(json), 200),
      );

      expect(repo.getById(1), throwsA(isA<BadResponseException>()));
    });
  });
}
