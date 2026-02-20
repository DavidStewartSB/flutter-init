import 'package:first_project/core/auth/auth_scope.dart';
import 'package:first_project/core/config/env.dart';
import 'package:flutter/material.dart';
import '../../core/http/api_client.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';
import 'auth_state.dart';

/// Login simples.
/// Boas práticas: sem token em memória global, salva no secure storage.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _username = TextEditingController(text: 'admin');
  final _password = TextEditingController(text: 'admin');

  bool _loading = false;
  String? _error;

  late final SecureStore _store;
  late final ApiClient _api;
  late final AuthRepository _authRepo;

  @override
  void initState() {
    super.initState();

    _store = SecureStore();
    _api = ApiClient(baseUrl: Env.apiUrl, secureStore: _store);
    _authRepo = AuthRepository(api: _api, secureStore: _store);
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _authRepo.login(
        username: _username.text.trim(),
        password: _password.text,
      );

      // Aqui a "magia do guard": ao setar auth = true, o router redireciona
      final authState = AuthScope.of(context);
      authState.setAuthenticated(true);
    } catch (e) {
      setState(() => _error = 'Login falhou: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Container(
            width: 420,
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(blurRadius: 18, color: Colors.black12),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Admin Login',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                TextField(
                  controller: _username,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 12),
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: Colors.red)),

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _login,
                    child: _loading
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Entrar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
