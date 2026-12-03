import 'package:wishlist/core/api/api_client.dart';
import 'package:wishlist/core/api/parse_or_throw.dart';
import 'package:wishlist/features/wishlist/wish.dart';

abstract interface class WishRepository {
  Future<List<Wish>> getAll();
  Future<Wish> getById(String id);
  Future<Wish> create(Wish draft);
  Future<Wish> update(Wish wish);
  Future<void> delete(String id);
}

/// R8: full CRUD against the MockAPI resource `wishes`.
/// POST expects 201, DELETE 200 or 204 (checked in ApiClient).
class HttpWishRepository implements WishRepository {
  HttpWishRepository(this._api, {required String prefix})
    : _path = '$prefix/wishes';

  final ApiClient _api;
  final String _path;

  @override
  Future<List<Wish>> getAll() async {
    final json = await _api.get(_path);
    return parseOrThrow(
      'wishes',
      () => [
        for (final e in json as List<dynamic>)
          Wish.fromJson(e as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<Wish> getById(String id) async => _one(await _api.get('$_path/$id'));

  @override
  Future<Wish> create(Wish draft) async =>
      // The server assigns the id.
      _one(await _api.post(_path, draft.toJson()..remove('id')));

  @override
  Future<Wish> update(Wish wish) async =>
      _one(await _api.put('$_path/${wish.id}', wish.toJson()));

  @override
  Future<void> delete(String id) => _api.delete('$_path/$id');

  Wish _one(Object? json) =>
      parseOrThrow('wish', () => Wish.fromJson(json as Map<String, dynamic>));
}
