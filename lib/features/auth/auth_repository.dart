import 'dart:convert';
import '../../core/http/api_client.dart';
import '../../core/storage/secure_store.dart';

/// Repositório de autenticação.
/// Angular paralelo: AuthService chamando HttpClient.
class AuthRepository {
  final ApiClient api;
  final SecureStore secureStore;

  AuthRepository({required this.api, required this.secureStore});

  /// Faz login e persiste o accessToken
  Future<void> login({
    required String username,
    required String password,
  }) async {
    final res = await api.post('/auth/login', {
      'username': username,
      'password': password,
    });

    if (res.statusCode != 200) {
      throw Exception('Falha no login (${res.statusCode})');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final token = data['accessToken'] as String;

    // Boa prática: salvar token em storage seguro
    await secureStore.saveToken(token);
  }

  Future<void> logout() async {
    await secureStore.clearToken();
  }

  Future<bool> hasToken() async {
    final token = await secureStore.readToken();
    return token != null && token.isNotEmpty;
  }
}
