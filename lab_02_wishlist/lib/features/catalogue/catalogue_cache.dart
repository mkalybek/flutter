import 'dart:convert';
import 'dart:io';

import 'package:wishlist/features/catalogue/product.dart';

/// The last good list, as a JSON file in the documents directory (R30, R32:
/// never the temporary directory, which the OS may clear).
class CatalogueCache {
  CatalogueCache(this._directory);

  /// getApplicationDocumentsDirectory in the app; injected so it stays testable.
  final Future<Directory> Function() _directory;

  Future<File> get _file async =>
      File('${(await _directory()).path}/catalogue_cache.json');

  Future<void> write(List<Product> items) async => (await _file).writeAsString(
    jsonEncode([for (final p in items) p.toJson()]),
  );

  /// null when there is no cache, or it cannot be read.
  Future<List<Product>?> read() async {
    final file = await _file;
    if (!await file.exists()) return null;
    try {
      final json = jsonDecode(await file.readAsString()) as List<dynamic>;
      return [
        for (final e in json) Product.fromJson(e as Map<String, dynamic>),
      ];
    } on Exception {
      return null; // a broken cache is the same as no cache
    } on TypeError {
      return null;
    }
  }
}
