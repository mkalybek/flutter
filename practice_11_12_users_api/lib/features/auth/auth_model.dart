import 'package:flutter/foundation.dart';
import 'package:users_api/core/storage/secure_store.dart';

/// A fake login with a real secure store.
class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {this._token});

  final SecureStore _store;
  String? _token;
  bool busy = false;

  bool get signedIn => _token != null;

  /// For the debug-only copy button; never logged.
  String? get token => _token;

  /// The fake: any password of 8+ characters (the form checks it) gives a
  /// token after one second.
  Future<void> login(String email, String password) async {
    busy = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(seconds: 1));
    final token = 'tok_${email.hashCode}';
    await _store.saveToken(token);
    _token = token;
    busy = false;
    notifyListeners();
  }

  Future<void> logout() async {
    await _store.clear();
    _token = null;
    notifyListeners();
  }
}
