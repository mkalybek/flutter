import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

// The real response of GET https://jsonplaceholder.typicode.com/users/1
const user1 = '''
{
  "id": 1,
  "name": "Leanne Graham",
  "username": "Bret",
  "email": "Sincere@april.biz",
  "address": {
    "street": "Kulas Light",
    "suite": "Apt. 556",
    "city": "Gwenborough",
    "zipcode": "92998-3874",
    "geo": {"lat": "-37.3159", "lng": "81.1496"}
  },
  "phone": "1-770-736-8031 x56442",
  "website": "hildegard.org",
  "company": {"name": "Romaguera-Crona"}
}''';

Map<String, dynamic> parse(String s) => jsonDecode(s) as Map<String, dynamic>;

void main() {
  group('User.fromJson', () {
    test('parses the real user 1', () {
      final user = User.fromJson(parse(user1));

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, -37.3159);
    });

    test('an id sent as a string throws TypeError', () {
      final json = parse(user1)..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('the planted bug: lat as a number throws TypeError', () {
      final json = {'lat': -37.3159, 'lng': '81.1496'};

      expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
