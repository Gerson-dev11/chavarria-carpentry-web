import 'package:final_project/core/routing/not_found_page.dart';
import 'package:final_project/core/routing/storefront_shell.dart';
import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/views/admin/admin_products_page.dart';
import 'package:final_project/views/auth/vista_login.dart';
import 'package:final_project/views/home/home_screen.dart';
import 'package:final_project/views/home/sections/carrito_detalle.dart';
import 'package:final_project/views/home/sections/catalogos.dart';
import 'package:final_project/views/home/sections/conditions/terms_conditions.dart';
import 'package:final_project/views/home/sections/favoritos.dart';
import 'package:final_project/views/home/sections/info_producto.dart';
import 'package:final_project/views/home/sections/realizar_compra.dart';
import 'package:final_project/views/home/sections/solicitar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

Page<void> _webPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 250),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return child;
      }
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: AnimatedBuilder(
          animation: curved,
          builder: (context, inner) => Transform.translate(
            offset: Offset(0, 8 * (1 - curved.value)),
            child: inner,
          ),
          child: child,
        ),
      );
    },
  );
}

GoRouter createAppRouter(AuthViewModel authViewModel) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: authViewModel,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAuth = authViewModel.isAuthenticated;

      if (location == '/admin') {
        if (!isAuth) {
          return '/admin/login';
        }
        if (authViewModel.isInitialized && !authViewModel.isAdmin) {
          return '/';
        }
      }

      if (location == '/admin/login' && isAuth) {
        if (authViewModel.isAdmin) {
          return '/admin';
        }
        return '/';
      }

      return null;
    },
    routes: [
      ShellRoute(
        builder: (context, state, child) => StorefrontShell(
          currentLocation: state.uri.path,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => _webPage(state, const HomePage()),
          ),
          GoRoute(
            path: '/catalogo',
            pageBuilder: (context, state) => _webPage(
              state,
              Productos(
                initialQuery: state.uri.queryParameters['q'],
                initialCategory: state.uri.queryParameters['categoria'],
                initialSort: state.uri.queryParameters['orden'],
                initialOnlyOffers:
                    state.uri.queryParameters['ofertas'] == 'true',
              ),
            ),
          ),
          GoRoute(
            path: '/producto/:id',
            pageBuilder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              final extra = state.extra;
              return _webPage(
                state,
                ProductDetailPage(
                  productId: id,
                  initialProducto: extra is Producto ? extra : null,
                ),
              );
            },
          ),
          GoRoute(
            path: '/carrito',
            pageBuilder: (context, state) => _webPage(state, const CartPage()),
          ),
          GoRoute(
            path: '/cotizar',
            pageBuilder: (context, state) =>
                _webPage(state, const RealizarCompraPage()),
          ),
          GoRoute(
            path: '/favoritos',
            pageBuilder: (context, state) =>
                _webPage(state, const FavoritosPage()),
          ),
          GoRoute(
            path: '/admin',
            pageBuilder: (context, state) =>
                _webPage(state, const AdminProductsPage()),
          ),
          GoRoute(
            path: '/admin/login',
            pageBuilder: (context, state) =>
                _webPage(state, const LoginPage()),
          ),
          GoRoute(
            path: '/terminos',
            pageBuilder: (context, state) =>
                _webPage(state, const TermsAndConditionsPage()),
          ),
          GoRoute(
            path: '/contacto',
            pageBuilder: (context, state) =>
                _webPage(state, const SoporteClientePage()),
          ),
          GoRoute(
            path: '/soporte',
            pageBuilder: (context, state) =>
                _webPage(state, const SoporteClientePage()),
          ),
        ],
      ),
    ],
    errorPageBuilder: (context, state) => _webPage(
      state,
      StorefrontShell(
        currentLocation: state.uri.path,
        child: NotFoundPage(attemptedLocation: state.uri.toString()),
      ),
    ),
  );
}
