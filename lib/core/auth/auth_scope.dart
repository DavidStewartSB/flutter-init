import 'package:flutter/material.dart';
import '../../features/auth/auth_state.dart';

/// Expondo o AuthState globalmente na árvore.
/// Angular paralelo: AuthService singleton via DI.
class AuthScope extends InheritedWidget {
  final AuthState authState;

  const AuthScope({super.key, required this.authState, required super.child});

  static AuthState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope não encontrado acima na árvore.');
    return scope!.authState;
  }

  @override
  bool updateShouldNotify(AuthScope oldWidget) =>
      oldWidget.authState != authState;
}
