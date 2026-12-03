import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/features/wishlist/duplicate_wish_exception.dart';
import 'package:wishlist/features/wishlist/priority.dart';
import 'package:wishlist/features/wishlist/wish.dart';
import 'package:wishlist/features/wishlist/wishlist_model.dart';

import '../../fakes/fakes.dart';

Wish wish(String id, int productId, String title) => Wish(
  id: id,
  productId: productId,
  title: title,
  price: 10,
  quantity: 1,
  priority: Priority.low,
  buyBy: DateTime(2027),
);

void main() {
  group('WishlistModel', () {
    test('load -> items from the repository', () async {
      final model = WishlistModel(FakeWishRepository());

      await model.load();

      expect(model.items, hasLength(1));
      expect(model.error, isNull);
    });

    test('load -> NoConnection sets error', () async {
      final model = WishlistModel(FakeWishRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });

    test('a product cannot be added twice', () async {
      final model = WishlistModel(FakeWishRepository());
      await model.load();

      expect(
        model.save(wish('', 101, 'Again')),
        throwsA(isA<DuplicateWishException>()),
      );
    });

    test('save adds the server version, delete removes it', () async {
      final model = WishlistModel(FakeWishRepository(seed: []));

      final saved = await model.save(wish('', 5, 'Mug'));
      expect(model.items.single.id, saved.id);
      expect(saved.id, isNotEmpty); // the id the "server" gave

      await model.delete(saved.id);
      expect(model.items, isEmpty);
    });

    test('sorted is by name and leaves the server order alone', () async {
      final model = WishlistModel(
        FakeWishRepository(seed: [wish('1', 1, 'b'), wish('2', 2, 'a')]),
      );
      await model.load();

      expect(model.sorted.map((w) => w.title), ['a', 'b']);
      expect(model.items.map((w) => w.title), ['b', 'a']);
    });
  });
}
