import 'package:go_router/go_router.dart';

import '../core/layout/app_shell.dart';
import '../features/auth/auth_state.dart';
import '../features/auth/login_page.dart';

import '../features/products/pages/products_page.dart';
import '../features/products/pages/product_details_page.dart';

import '../features/categories/pages/category_page.dart';
import '../features/categories/pages/category_details_page.dart';

GoRouter buildRouter(AuthState authState) {
  return GoRouter(
    // ✅ começa no login
    initialLocation: '/login',

    // ✅ reavalia redirects quando auth muda
    refreshListenable: authState,

    redirect: (context, state) {
      final loggedIn = authState.isAuthenticated;

      final isGoingToLogin = state.matchedLocation == '/login';

      // Rotas “públicas” (sem auth) — hoje só login
      if (!loggedIn) {
        return isGoingToLogin ? null : '/login';
      }

      // Se já está logado, evita voltar pro login
      if (loggedIn && isGoingToLogin) return '/products';

      return null;
    },

    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),

      // ✅ Shell SEMPRE registrado
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Products
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/products',
                builder: (context, state) => const ProductsPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      return (id == null)
                          ? const ProductsPage()
                          : ProductDetailsPage(productId: id);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Branch 1: Categories
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/categories',
                builder: (context, state) => const CategoryPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      final id = int.tryParse(state.pathParameters['id'] ?? '');
                      return (id == null)
                          ? const CategoryPage()
                          : CategoryDetailsPage(categoryId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
