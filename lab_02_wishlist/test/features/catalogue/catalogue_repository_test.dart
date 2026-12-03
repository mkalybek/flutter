import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wishlist/core/api/api_client.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/features/catalogue/catalogue_cache.dart';
import 'package:wishlist/features/catalogue/catalogue_repository.dart';

import 'product_fixture.dart';

HttpCatalogueRepository repo(
  MockClientHandler handler, {
  CatalogueCache? cache,
}) => HttpCatalogueRepository(
  ApiClient(MockClient(handler), host: 'dummyjson.com'),
  cache: cache,
);

void main() {
  group('HttpCatalogueRepository maps failures', () {
    test('404 -> NotFoundException', () {
      final r = repo((_) async => http.Response('{"message":"no"}', 404));

      expect(r.getById(999), throwsA(isA<NotFoundException>()));
    });

    test('500 -> ServerException', () {
      final r = repo((_) async => http.Response('', 500));

      expect(r.search(''), throwsA(isA<ServerException>()));
    });

    test('SocketException and no cache -> NoConnectionException', () {
      final r = repo((_) => throw const SocketException('down'));

      expect(r.search(''), throwsA(isA<NoConnectionException>()));
    });

    test('a wrong type -> BadResponseException naming the resource', () {
      final r = repo(
        (_) async => http.Response(
          product101.replaceFirst('"price": 549.99', '"price": "549.99"'),
          200,
        ),
      );

      expect(
        r.getById(101),
        throwsA(
          isA<BadResponseException>().having(
            (e) => e.message,
            'message',
            contains('product 101'),
          ),
        ),
      );
    });

    test('offline with a cache -> the cached list, marked stale', () async {
      final dir = await Directory.systemTemp.createTemp('cache');
      addTearDown(() => dir.delete(recursive: true));
      final cache = CatalogueCache(() async => dir);
      final online = repo(
        (_) async => http.Response('{"products":[$product101]}', 200),
        cache: cache,
      );
      final offline = repo(
        (_) => throw const SocketException('down'),
        cache: cache,
      );

      await online.search('');
      final result = await offline.search('');

      expect(result.stale, isTrue);
      expect(result.items.single.id, 101);
    });
  });
}
