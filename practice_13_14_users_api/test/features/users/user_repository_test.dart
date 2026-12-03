import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user_repository.dart';

UserRepository repoAnswering(MockClientHandler handler) =>
    HttpUserRepository(ApiClient(MockClient(handler)));

void main() {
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

    test('lat as a number -> BadResponseException, not a crash', () {
      const body =
          '{"id":1,"name":"Leanne Graham","username":"Bret","email":"a@b.c",'
          '"address":{"street":"Kulas Light","city":"Gwenborough",'
          '"geo":{"lat":-37.3159,"lng":"81.1496"}}}';
      final repo = repoAnswering((_) async => http.Response(body, 200));

      expect(repo.getById(1), throwsA(isA<BadResponseException>()));
    });
  });
}
