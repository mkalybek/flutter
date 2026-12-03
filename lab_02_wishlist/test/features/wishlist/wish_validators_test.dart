import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist/features/wishlist/wish_validators.dart';

void main() {
  test('quantity must be a whole number from 1 to 99', () {
    expect(WishValidators.quantity('3'), isNull);
    expect(WishValidators.quantity('0'), isNotNull);
    expect(WishValidators.quantity('1.5'), isNotNull);
    expect(WishValidators.quantity(''), isNotNull);
  });

  test('title is required, a date is required', () {
    expect(WishValidators.title('  '), isNotNull);
    expect(WishValidators.buyBy(null), isNotNull);
    expect(WishValidators.buyBy(DateTime(2027)), isNull);
  });
}
