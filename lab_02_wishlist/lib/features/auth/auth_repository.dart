import 'package:wishlist/core/api/api_client.dart';
import 'package:wishlist/core/api/parse_or_throw.dart';

abstract interface class AuthRepository {
  /// Returns the access token. Throws ApiException on a wrong password.
  Future<String> login(String username, String password);
}

/// dummyjson.com/auth/login: a real JWT, a real 400 on bad credentials.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api);

  final ApiClient _api;

  @override
  Future<String> login(String username, String password) async {
    final json = await _api.post('/auth/login', {
      'username': username,
      'password': password,
      'expiresInMins': 60,
    });
    return parseOrThrow(
      'login',
      () => (json as Map<String, dynamic>)['accessToken'] as String,
    );
  }
}
