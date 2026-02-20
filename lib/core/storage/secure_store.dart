import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Armazena dados sensíveis (token) com segurança.
/// Angular paralelo: localStorage, mas aqui é "secure storage".
class SecureStore {
  // Storage seguro (Keychain iOS / Keystore Android)
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const _kAccessToken = 'access_token';

  Future<void> saveToken(String token) async {
    await _storage.write(key: _kAccessToken, value: token);
  }

  Future<String?> readToken() async {
    return _storage.read(key: _kAccessToken);
  }

  Future<void> clearToken() async {
    await _storage.delete(key: _kAccessToken);
  }
}
