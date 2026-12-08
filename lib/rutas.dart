import 'package:final_project/data/models/productos.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/views/admin/admin_products_page.dart';
import 'package:final_project/views/auth/view_olvidepass.dart';
import 'package:final_project/views/auth/vista_login.dart';
import 'package:final_project/views/auth/vista_register.dart';
import 'package:final_project/views/home/home_screen.dart';
import 'package:final_project/views/home/sections/carrito_detalle.dart';
import 'package:final_project/views/home/sections/catalogos.dart';
import 'package:final_project/views/home/sections/conditions/terms_conditions.dart';
import 'package:final_project/views/home/sections/favoritos.dart';
import 'package:final_project/views/home/sections/info_producto.dart';
import 'package:final_project/views/home/sections/perfil.dart';
import 'package:final_project/views/home/sections/realizar_compra.dart';
import 'package:final_project/views/home/sections/solicitar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

GoRouter createAppRouter(AuthViewModel authViewModel) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: authViewModel,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isAuth = authViewModel.isAuthenticated;

      if (location == '/admin') {
        if (!isAuth) return '/login';
        if (authViewModel.isInitialized && !authViewModel.isAdmin) {
          return '/';
        }
      }

      if ((location == '/favoritos' ||
              location == '/pedidos' ||
              location == '/cotizar') &&
          !isAuth) {
        return '/login';
      }

      if ((location == '/login' || location == '/registro') && isAuth) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/catalogo',
        builder: (context, state) => Productos(
          initialQuery: state.uri.queryParameters['q'],
          initialCategory: state.uri.queryParameters['categoria'],
        ),
      ),
      GoRoute(
        path: '/producto/:id',
        builder: (context, state) {
          final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
          final extra = state.extra;
          return ProductDetailPage(
            productId: id,
            initialProducto: extra is Producto ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/carrito',
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: '/cotizar',
        builder: (context, state) => const RealizarCompraPage(),
      ),
      GoRoute(
        path: '/pedidos',
        builder: (context, state) => const PerfilUsuarioPage(initialTab: 'pedidos'),
      ),
      GoRoute(
        path: '/perfil',
        builder: (context, state) => const PerfilUsuarioPage(initialTab: 'perfil'),
      ),
      GoRoute(
        path: '/favoritos',
        builder: (context, state) => const FavoritosPage(),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminProductsPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/registro',
        builder: (context, state) => const RegistroPage(),
      ),
      GoRoute(
        path: '/olvide-password',
        builder: (context, state) => const VistaOlvidePassword(),
      ),
      GoRoute(
        path: '/terminos',
        builder: (context, state) => const TermsAndConditionsPage(),
      ),
      GoRoute(
        path: '/soporte',
        builder: (context, state) => const SoporteClientePage(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(
        title: const Text('Página no encontrada'),
        backgroundColor: const Color(0xFF333333),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.explore_off, size: 64, color: Colors.orange),
              const SizedBox(height: 16),
              const Text(
                'La ruta solicitada no existe.',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => context.go('/'),
                icon: const Icon(Icons.home),
                label: const Text('Volver al inicio'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
