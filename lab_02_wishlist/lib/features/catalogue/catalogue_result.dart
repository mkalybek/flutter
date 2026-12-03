import 'package:wishlist/features/catalogue/product.dart';

/// A list plus where it came from: [stale] is true when it is the offline cache.
class CatalogueResult {
  const CatalogueResult(this.items, {this.stale = false});

  final List<Product> items;
  final bool stale;
}
