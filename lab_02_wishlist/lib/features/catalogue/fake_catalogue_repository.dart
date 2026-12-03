import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/features/catalogue/catalogue_repository.dart';
import 'package:wishlist/features/catalogue/catalogue_result.dart';
import 'package:wishlist/features/catalogue/dimensions.dart';
import 'package:wishlist/features/catalogue/product.dart';

/// Deterministic and offline (R7): the tests and USE_FAKES=true use it.
class FakeCatalogueRepository implements CatalogueRepository {
  FakeCatalogueRepository({
    this.fail = false,
    this.stale = false,
    this.delay = Duration.zero,
  });

  /// Throw NoConnectionException instead of answering.
  final bool fail;

  /// Answer as if the list came from the offline cache.
  final bool stale;
  final Duration delay;

  static const products = [
    Product(
      id: 101,
      title: 'Apple AirPods Max Silver',
      description: 'Over-ear headphones with active noise cancellation.',
      category: 'mobile-accessories',
      price: 549.99,
      rating: 3.47,
      stock: 59,
      thumbnail: '',
      dimensions: Dimensions(width: 24.88, height: 14.9, depth: 27.54),
      brand: 'Apple',
    ),
    Product(
      id: 111,
      title: 'Selfie Stick Monopod',
      description: 'An extendable stick for better selfies.',
      category: 'mobile-accessories',
      price: 12.99,
      rating: 4.2,
      stock: 0,
      thumbnail: '',
      dimensions: Dimensions(width: 4, height: 80, depth: 4),
    ),
  ];

  Future<void> _wait() async {
    // No timer when there is no delay, so widget tests leave nothing pending.
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<CatalogueResult> search(
    String query, {
    String sortBy = 'title',
  }) async {
    await _wait();
    final q = query.toLowerCase();
    return CatalogueResult([
      for (final p in products)
        if (p.title.toLowerCase().contains(q)) p,
    ], stale: stale);
  }

  @override
  Future<Product> getById(int id) async {
    await _wait();
    return products.firstWhere(
      (p) => p.id == id,
      orElse: () => throw NotFoundException('/products/$id'),
    );
  }
}
