import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/features/users/user.dart';

/// The contract the model depends on. The model never knows which one it got.
abstract interface class UserRepository {
  Future<List<User>> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<User>> getAll() async {
    final json = await _api.get('/users') as List<dynamic>;
    return [for (final e in json) User.fromJson(e as Map<String, dynamic>)];
  }

  @override
  Future<User> getById(int id) async =>
      User.fromJson(await _api.get('/users/$id') as Map<String, dynamic>);

  @override
  Future<User> create(User draft) async => User.fromJson(
    await _api.post('/users', draft.toJson()) as Map<String, dynamic>,
  );
}
