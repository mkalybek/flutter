import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/features/wishlist/priority.dart';
import 'package:wishlist/features/wishlist/wish.dart';
import 'package:wishlist/features/wishlist/wish_repository.dart';

/// In-memory CRUD, deterministic (R7). [fail] makes every call throw
/// NoConnectionException.
class FakeWishRepository implements WishRepository {
  FakeWishRepository({
    this.fail = false,
    this.delay = Duration.zero,
    List<Wish>? seed,
  }) : _items = [...(seed ?? _seed)];

  final bool fail;
  final Duration delay;
  final List<Wish> _items;
  int _nextId = 100;

  static final _seed = [
    Wish(
      id: '1',
      productId: 101,
      title: 'Apple AirPods Max Silver',
      price: 549.99,
      quantity: 1,
      priority: Priority.high,
      buyBy: DateTime(2026, 12, 24),
      notes: 'Birthday',
    ),
  ];

  Future<void> _wait() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<Wish>> getAll() async {
    await _wait();
    return List.unmodifiable(_items);
  }

  @override
  Future<Wish> getById(String id) async {
    await _wait();
    return _items.firstWhere(
      (w) => w.id == id,
      orElse: () => throw NotFoundException('/wishes/$id'),
    );
  }

  @override
  Future<Wish> create(Wish draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<Wish> update(Wish wish) async {
    await _wait();
    final i = _items.indexWhere((w) => w.id == wish.id);
    if (i < 0) throw NotFoundException('/wishes/${wish.id}');
    _items[i] = wish;
    return wish;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _items.removeWhere((w) => w.id == id);
  }
}
