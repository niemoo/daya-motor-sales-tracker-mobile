import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile/core/local/token_storage.dart';

class SecureTokenStorage implements TokenStorage {
  static const _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  const SecureTokenStorage(this._storage);

  @override
  Future<void> saveToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  @override
  Future<String?> getToken() => _storage.read(key: _tokenKey);

  @override
  Future<void> clearToken() => _storage.delete(key: _tokenKey);
}
