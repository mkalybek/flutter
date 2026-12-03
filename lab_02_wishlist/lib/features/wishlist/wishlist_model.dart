import 'package:flutter/foundation.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/features/wishlist/duplicate_wish_exception.dart';
import 'package:wishlist/features/wishlist/wish.dart';
import 'package:wishlist/features/wishlist/wish_repository.dart';

/// R17: owns the wishlist. Takes its repository, never builds one.
class WishlistModel extends ChangeNotifier {
  WishlistModel(this._repo);

  final WishRepository _repo;

  bool loading = false;

  /// A save or delete is in flight (R26: buttons are disabled meanwhile).
  bool busy = false;
  ApiException? error;
  List<Wish> items = const [];

  /// Sorted copy: the server's order in [items] is never mutated.
  List<Wish> get sorted => [...items]
    ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));

  int get count => items.length;

  bool contains(int productId) => items.any((w) => w.productId == productId);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repo.getAll();
    } on ApiException catch (e) {
      error = e;
    }
    loading = false;
    notifyListeners();
  }

  /// Creates or updates. Returns the server's version, which replaces ours
  /// (R23: the list shows the server's answer, not a local guess).
  /// Throws [ApiException] or [DuplicateWishException] to the caller.
  Future<Wish> save(Wish wish) async {
    if (wish.isNew && contains(wish.productId)) {
      throw DuplicateWishException(wish.productId);
    }
    busy = true;
    notifyListeners();
    try {
      final saved = wish.isNew
          ? await _repo.create(wish)
          : await _repo.update(wish);
      items = [
        for (final w in items)
          if (w.id != saved.id) w,
        saved,
      ];
      return saved;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Removes the item only after the server said yes.
  Future<void> delete(String id) async {
    busy = true;
    notifyListeners();
    try {
      await _repo.delete(id);
      items = [
        for (final w in items)
          if (w.id != id) w,
      ];
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
