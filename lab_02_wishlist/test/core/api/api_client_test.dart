import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:wishlist/core/api/api_client.dart';
import 'package:wishlist/core/api/api_exception.dart';

import '../../fakes/fakes.dart';

void main() {
  group('ApiClient', () {
    test('adds the Bearer token from the store (R9)', () async {
      http.BaseRequest? sent;
      final api = ApiClient(
        MockClient((request) async {
          sent = request;
          return http.Response('{}', 200);
        }),
        host: 'example.com',
        store: MemorySecureStore('t0ken'),
      );

      await api.get('/x');

      expect(sent?.headers['Authorization'], 'Bearer t0ken');
    });

    test('a 200 where 201 is not allowed -> BadResponseException', () {
      final api = ApiClient(
        MockClient((_) async => http.Response('{}', 202)),
        host: 'example.com',
      );

      expect(api.post('/x', {}), throwsA(isA<BadResponseException>()));
    });

    test('a 400 carries the server message', () {
      final api = ApiClient(
        MockClient(
          (_) async => http.Response('{"message":"Invalid credentials"}', 400),
        ),
        host: 'example.com',
      );

      expect(
        api.get('/x'),
        throwsA(
          isA<ClientErrorException>().having(
            (e) => e.message,
            'message',
            'Invalid credentials',
          ),
        ),
      );
    });
  });
}
