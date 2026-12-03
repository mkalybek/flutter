import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/features/users/user.dart';

class UserRepository {
  UserRepository(this._api);

  final ApiClient _api;

  Future<List<User>> getAll() async {
    final json = await _api.get('/users') as List<dynamic>;
    return [for (final e in json) User.fromJson(e as Map<String, dynamic>)];
  }

  Future<User> getById(int id) async =>
      User.fromJson(await _api.get('/users/$id') as Map<String, dynamic>);

  Future<User> create(User draft) async => User.fromJson(
    await _api.post('/users', draft.toJson()) as Map<String, dynamic>,
  );
}
