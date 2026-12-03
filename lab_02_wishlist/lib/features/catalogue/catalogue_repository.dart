import 'package:wishlist/core/api/api_client.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/core/api/parse_or_throw.dart';
import 'package:wishlist/features/catalogue/catalogue_cache.dart';
import 'package:wishlist/features/catalogue/catalogue_result.dart';
import 'package:wishlist/features/catalogue/product.dart';

abstract interface class CatalogueRepository {
  Future<CatalogueResult> search(String query, {String sortBy = 'title'});
  Future<Product> getById(int id);
}

class HttpCatalogueRepository implements CatalogueRepository {
  HttpCatalogueRepository(this._api, {this.cache});

  final ApiClient _api;
  final CatalogueCache? cache;

  /// R22: the API filters (q, sortBy); we never fetch everything and filter here.
  @override
  Future<CatalogueResult> search(
    String query, {
    String sortBy = 'title',
  }) async {
    try {
      final json = await _api.get('/products/search', {
        'q': query,
        'limit': '30',
        'sortBy': sortBy,
        'order': 'asc',
      });
      final items = parseOrThrow('products', () {
        final list =
            (json as Map<String, dynamic>)['products'] as List<dynamic>;
        return [
          for (final e in list) Product.fromJson(e as Map<String, dynamic>),
        ];
      });
      await cache?.write(items);
      return CatalogueResult(items);
    } on NoConnectionException {
      // R30: offline -> the last good list, flagged; no cache -> honest error.
      final cached = await cache?.read();
      if (cached == null) rethrow;
      return CatalogueResult(cached, stale: true);
    }
  }

  @override
  Future<Product> getById(int id) async {
    final json = await _api.get('/products/$id');
    return parseOrThrow(
      'product $id',
      () => Product.fromJson(json as Map<String, dynamic>),
    );
  }
}
