import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wishlist/core/api/api_client.dart';
import 'package:wishlist/features/wishlist/wish.dart';
import 'package:wishlist/features/wishlist/wish_repository.dart';

import 'wish_test.dart' show wishJson;

void main() {
  test('create POSTs JSON without an id and accepts 201', () async {
    late http.Request sent;
    final repo = HttpWishRepository(
      ApiClient(
        MockClient((request) async {
          sent = request;
          return http.Response(wishJson, 201);
        }),
        host: 'x.mockapi.io',
      ),
      prefix: '/api/v1',
    );
    final draft = Wish.fromJson({
      ...Wish.fromJson(_parse()).toJson(),
      'id': '',
    });

    final saved = await repo.create(draft);

    expect(sent.method, 'POST');
    expect(sent.url.path, '/api/v1/wishes');
    expect(sent.headers['Content-Type'], startsWith('application/json'));
    expect(sent.body, isNot(contains('"id"')));
    expect(saved.id, '7');
  });

  test('delete accepts 204 No Content', () async {
    final repo = HttpWishRepository(
      ApiClient(
        MockClient((_) async => http.Response('', 204)),
        host: 'x.mockapi.io',
      ),
      prefix: '/api/v1',
    );

    await expectLater(repo.delete('7'), completes);
  });
}

Map<String, dynamic> _parse() => {
  'id': '7',
  'productId': 101,
  'title': 'AirPods Max',
  'price': 549.99,
  'quantity': 2,
  'priority': 'high',
  'buyBy': '2026-12-24T00:00:00.000',
};
