import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

import '../../fixtures/user1_json.dart';

Map<String, dynamic> user1() => jsonDecode(user1Json) as Map<String, dynamic>;

void main() {
  group('User.fromJson', () {
    test('the real user 1 parses', () {
      final user = User.fromJson(user1());

      expect(user.name, 'Leanne Graham');
      expect(user.address.city, 'Gwenborough');
      expect(user.address.geo.lat, -37.3159); // a double, not the string
    });

    test('"id" as a string throws TypeError: the cast is a claim', () {
      final json = user1()..['id'] = '1';

      expect(() => User.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('the planted bug: "lat" as a number throws in Geo.fromJson', () {
      final json = {'lat': -37.3159, 'lng': '81.1496'};

      expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
