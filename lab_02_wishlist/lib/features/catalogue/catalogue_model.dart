import 'package:flutter/foundation.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/features/catalogue/catalogue_repository.dart';
import 'package:wishlist/features/catalogue/product.dart';

/// R17: owns loading / error / items for the catalogue. No BuildContext here.
class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repo, {this.sortBy = 'title'});

  final CatalogueRepository _repo;

  String sortBy;
  String query = '';
  bool loading = false;
  bool stale = false;
  ApiException? error;
  List<Product> items = const [];

  // R12: each load gets a number; an answer to an older load is ignored, so a
  // slow first search can never overwrite a newer one.
  int _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.search(query, sortBy: sortBy);
      if (generation != _generation) return;
      items = result.items;
      stale = result.stale;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  Future<void> search(String value) {
    query = value.trim();
    return load();
  }

  Future<void> sort(String by) {
    sortBy = by;
    return load();
  }

  Future<Product> product(int id) => _repo.getById(id);
}
