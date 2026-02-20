import 'package:flutter/foundation.dart';

/// Estado global de autenticação.
/// Angular paralelo: AuthService com BehaviorSubject<User|null>.
class AuthState extends ChangeNotifier {
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  /// Usado pelo router para saber quando reavaliar guards
  void setAuthenticated(bool value) {
    _isAuthenticated = value;
    notifyListeners();
  }
}
