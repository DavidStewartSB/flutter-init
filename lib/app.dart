import 'package:flutter/material.dart';
import 'core/auth/auth_scope.dart';
import 'features/auth/auth_state.dart';
import 'router/app_router.dart';

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final authState = AuthState();

  @override
  Widget build(BuildContext context) {
    final router = buildRouter(authState);

    return AuthScope(
      authState: authState,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: router,
      ),
    );
  }
}
