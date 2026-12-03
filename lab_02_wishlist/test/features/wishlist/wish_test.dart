import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist/features/wishlist/priority.dart';
import 'package:wishlist/features/wishlist/wish.dart';

// What MockAPI returns for one wish: string id, ISO date.
const wishJson = '''
{"id":"7","productId":101,"title":"AirPods Max","price":549.99,"quantity":2,
 "priority":"high","buyBy":"2026-12-24T00:00:00.000","notes":null,"bought":false}''';

Map<String, dynamic> parse(String s) => jsonDecode(s) as Map<String, dynamic>;

void main() {
  group('Wish', () {
    test('fromJson reads the MockAPI shape', () {
      final w = Wish.fromJson(parse(wishJson));

      expect(w.id, '7');
      expect(w.priority, Priority.high);
      expect(w.buyBy, DateTime(2026, 12, 24));
      expect(w.notes, isNull);
    });

    test('a quantity sent as a string throws TypeError', () {
      final json = parse(wishJson)..['quantity'] = '2';

      expect(() => Wish.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('toJson round-trips', () {
      final w = Wish.fromJson(parse(wishJson));

      expect(Wish.fromJson(w.toJson()).toJson(), w.toJson());
    });

    test('total and daysLeft are derived', () {
      final w = Wish.fromJson(parse(wishJson));

      expect(w.total, closeTo(1099.98, 0.001));
      expect(w.daysLeft(DateTime(2026, 12, 20, 18)), 4);
    });
  });
}
