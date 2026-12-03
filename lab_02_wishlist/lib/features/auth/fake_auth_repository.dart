import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/features/auth/auth_repository.dart';

/// Any password works except "wrong", which fails like the real server does.
class FakeAuthRepository implements AuthRepository {
  @override
  Future<String> login(String username, String password) async {
    if (password == 'wrong') {
      throw const ClientErrorException(400, 'Invalid credentials');
    }
    return 'fake-token-$username';
  }
}
