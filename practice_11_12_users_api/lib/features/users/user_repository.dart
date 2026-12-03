import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

/// Screens ask for models and get models, or one of our exceptions.
class UserRepository {
  UserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  /// Fresh from the server (and saved), or the saved list when there is no
  /// network. Nothing saved -> the honest NoConnectionException.
  Future<({List<User> items, bool fromCache})> getAll() async {
    try {
      final fresh = await _fetch();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    final json = await _api.get('/users');
    return _parse(
      'users',
      () => [
        for (final e in json as List<dynamic>)
          User.fromJson(e as Map<String, dynamic>),
      ],
    );
  }

  Future<User> getById(int id) async {
    final json = await _api.get('/users/$id');
    return _parse(
      'users/$id',
      () => User.fromJson(json as Map<String, dynamic>),
    );
  }

  /// The server echoes what we sent and adds the id (11).
  Future<User> create(User draft) async {
    final json = await _api.post('/users', draft.toJson()..remove('id'));
    return _parse('users', () => User.fromJson(json as Map<String, dynamic>));
  }

  // A cast that throws in fromJson is the server breaking the contract.
  T _parse<T>(String where, T Function() parse) {
    try {
      return parse();
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$where: ${e.message}'); // double.parse
    }
  }
}
