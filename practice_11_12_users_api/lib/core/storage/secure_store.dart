import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Keychain on iOS, Keystore-encrypted storage on Android. Anything that lets
/// someone *be* you goes here, never into shared_preferences.
class SecureStore {
  const SecureStore();

  static const _storage = FlutterSecureStorage();
  static const _key = 'token';

  Future<void> saveToken(String token) =>
      _storage.write(key: _key, value: token);

  Future<String?> readToken() => _storage.read(key: _key);

  Future<void> clear() => _storage.delete(key: _key);
}
