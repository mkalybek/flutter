import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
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
    final json = await _api.get('/users');
    return _parse(
      () => [
        for (final e in json as List<dynamic>)
          User.fromJson(e as Map<String, dynamic>),
      ],
    );
  }

  @override
  Future<User> getById(int id) async {
    final json = await _api.get('/users/$id');
    return _parse(() => User.fromJson(json as Map<String, dynamic>));
  }

  @override
  Future<User> create(User draft) async {
    final json = await _api.post('/users', draft.toJson());
    return _parse(() => User.fromJson(json as Map<String, dynamic>));
  }

  // fromJson throws where the data is wrong (#0 in the trace), but the fix
  // belongs here: the server broke the contract, so the screen gets an
  // ApiException it can show instead of a crash.
  T _parse<T>(T Function() parse) {
    try {
      return parse();
    } on TypeError catch (e) {
      throw BadResponseException('users: $e');
    }
  }
}
