import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

/// A list of users, and whether it is the saved copy (no network).
typedef UsersResult = ({List<User> items, bool fromCache});

/// The contract the model depends on: users in, one of our exceptions out.
/// The model never knows whether it got the real one or the fake.
abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

/// The real one: the wire (ApiClient) plus the disk (UsersCache).
class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  /// Fresh from the server (and saved), or the saved list when there is no
  /// network. Nothing saved -> the honest NoConnectionException.
  @override
  Future<UsersResult> getAll() async {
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

  @override
  Future<User> getById(int id) async {
    final json = await _api.get('/users/$id');
    return _parse(
      'users/$id',
      () => User.fromJson(json as Map<String, dynamic>),
    );
  }

  /// The server echoes what we sent and adds the id (11).
  @override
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
