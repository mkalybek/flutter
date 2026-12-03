import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:wishlist/core/storage/secure_store.dart';

/// Keychain on iOS, encrypted storage on Android. Never shared_preferences.
class FlutterSecureStore implements SecureStore {
  const FlutterSecureStore();

  static const _storage = FlutterSecureStorage();
  static const _key = 'token';

  @override
  Future<String?> readToken() => _storage.read(key: _key);

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: _key, value: token);

  @override
  Future<void> deleteToken() => _storage.delete(key: _key);
}
