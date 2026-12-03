import 'package:flutter_test/flutter_test.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/features/catalogue/catalogue_model.dart';

import '../../fakes/fakes.dart';

void main() {
  group('CatalogueModel', () {
    test('load -> items from the repository', () async {
      final model = CatalogueModel(FakeCatalogueRepository());

      await model.load();

      expect(model.items, hasLength(2));
      expect(model.loading, isFalse);
      expect(model.error, isNull);
    });

    test('load -> NoConnection sets error', () async {
      final model = CatalogueModel(FakeCatalogueRepository(fail: true));

      await model.load();

      expect(model.error, isA<NoConnectionException>());
      expect(model.loading, isFalse);
    });

    test('a cached answer sets stale', () async {
      final model = CatalogueModel(FakeCatalogueRepository(stale: true));

      await model.load();

      expect(model.stale, isTrue);
    });
  });
}
