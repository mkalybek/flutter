import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist/features/catalogue/product.dart';

import 'product_fixture.dart';

Map<String, dynamic> parse(String s) => jsonDecode(s) as Map<String, dynamic>;

void main() {
  group('Product.fromJson', () {
    test('parses the real product, nested dimensions included', () {
      final p = Product.fromJson(parse(product101));

      expect(p.title, 'Apple AirPods Max Silver');
      expect(p.dimensions.width, 24.88);
      expect(p.dimensions.depth, 27.0); // an int in JSON, a double here
    });

    test('a price sent as a string throws TypeError', () {
      final json = parse(product101)..['price'] = '549.99';

      expect(() => Product.fromJson(json), throwsA(isA<TypeError>()));
    });

    test('brand is optional', () {
      final json = parse(product101)..remove('brand');

      expect(Product.fromJson(json).brand, isNull);
    });

    test('toJson round-trips', () {
      final p = Product.fromJson(parse(product101));

      expect(
        Product.fromJson(jsonDecode(jsonEncode(p.toJson()))).toJson(),
        p.toJson(),
      );
    });
  });
}
