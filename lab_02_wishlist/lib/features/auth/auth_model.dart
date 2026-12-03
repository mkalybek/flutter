import 'package:flutter/foundation.dart';
import 'package:wishlist/core/api/api_exception.dart';
import 'package:wishlist/core/storage/secure_store.dart';
import 'package:wishlist/features/auth/auth_repository.dart';

/// Signs in and out. The token goes straight to [SecureStore] (R29); no screen
/// and no repository ever holds it (R9).
class AuthModel extends ChangeNotifier {
  AuthModel(this._repo, this._store);

  final AuthRepository _repo;
  final SecureStore _store;

  bool busy = false;
  ApiException? error;

  Future<bool> signIn(String username, String password) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await _store.writeToken(await _repo.login(username, password));
      return true;
    } on ApiException catch (e) {
      error = e;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() => _store.deleteToken();
}
