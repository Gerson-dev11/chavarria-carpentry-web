import 'dart:async';
import 'dart:typed_data';
import 'package:final_project/data/services/auth_service.dart';
import 'package:final_project/data/services/cart_service.dart';
import 'package:final_project/data/services/favorites_service.dart';
import 'package:final_project/data/services/pedidos.dart';
import 'package:final_project/data/services/products_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Estado compartido en memoria para ejecutar la app localmente sin Supabase.
class LocalDemoStore {
  static final LocalDemoStore instance = LocalDemoStore._();
  LocalDemoStore._();

  final StreamController<AuthState> authController =
      StreamController<AuthState>.broadcast();

  User? currentUser;

  final Map<String, Map<String, dynamic>> profiles = {
    'demo-customer-id': {
      'id': 'demo-customer-id',
      'nombre': 'Cliente Demo',
      'correo': 'cliente@chavarria.demo',
      'dui': '12345678-9',
      'direccion': 'Colonia San Francisco, San Miguel',
      'telefono': '71234567',
      'role': 'customer',
      'created_at': DateTime.now().toIso8601String(),
    },
    'demo-admin-id': {
      'id': 'demo-admin-id',
      'nombre': 'Admin Chavarría',
      'correo': 'admin@chavarria.demo',
      'dui': '98765432-1',
      'direccion': 'Ruta Militar, San Miguel',
      'telefono': '72223344',
      'role': 'admin',
      'created_at': DateTime.now().toIso8601String(),
    },
  };

  final Map<String, String> passwords = {
    'cliente@chavarria.demo': 'Demo1234!',
    'admin@chavarria.demo': 'Admin1234!',
  };

  final List<Map<String, dynamic>> categorias = [
    {'id_categoria': 1, 'nombre': 'Sala de estar', 'descripcion': 'Muebles de sala'},
    {'id_categoria': 2, 'nombre': 'Comedor', 'descripcion': 'Mesas y sillas'},
    {'id_categoria': 3, 'nombre': 'Dormitorio', 'descripcion': 'Camas y roperos'},
    {'id_categoria': 4, 'nombre': 'Oficina', 'descripcion': 'Escritorios y libreros'},
    {'id_categoria': 5, 'nombre': 'Almacenamiento', 'descripcion': 'Estantes y alacenas'},
    {'id_categoria': 6, 'nombre': 'Exterior', 'descripcion': 'Terraza y jardín'},
  ];

  int _nextProductId = 11;
  final List<Map<String, dynamic>> productos = [
    {
      'id_producto': 1,
      'nombre': 'Mesa de Comedor Roble',
      'descripcion': 'Mesa artesanal para 6 personas en madera de roble.',
      'id_categoria': 2,
      'categorias': {'nombre': 'Comedor'},
      'precio': 420.00,
      'dimensiones': '180x90x75 cm',
      'material': 'Roble',
      'peso': 48.0,
      'porcentaje_descuento': 15,
      'stock': 6,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'assets/images/prod_mesa_comedor.png',
      'codigo_barras': 'CHV-001',
    },
    {
      'id_producto': 2,
      'nombre': 'Escritorio Ejecutivo Cedro',
      'descripcion': 'Escritorio amplio con dos gavetas y acabado mate.',
      'id_categoria': 4,
      'categorias': {'nombre': 'Oficina'},
      'precio': 285.00,
      'dimensiones': '140x65x75 cm',
      'material': 'Cedro',
      'peso': 32.0,
      'porcentaje_descuento': 10,
      'stock': 8,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'assets/images/home4.png',
      'codigo_barras': 'CHV-002',
    },
    {
      'id_producto': 3,
      'nombre': 'Cama Matrimonial Pino',
      'descripcion': 'Estructura sólida en pino tratado con cabecera clásica.',
      'id_categoria': 3,
      'categorias': {'nombre': 'Dormitorio'},
      'precio': 360.00,
      'dimensiones': '190x140x110 cm',
      'material': 'Pino',
      'peso': 55.0,
      'porcentaje_descuento': 0,
      'stock': 4,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'https://cdn.pixabay.com/photo/2020/10/18/09/16/bedroom-5664221_1280.jpg',
      'codigo_barras': 'CHV-003',
    },
    {
      'id_producto': 4,
      'nombre': 'Estante Modular 5 Niveles',
      'descripcion': 'Estante abierto ideal para sala o estudio.',
      'id_categoria': 5,
      'categorias': {'nombre': 'Almacenamiento'},
      'precio': 165.00,
      'dimensiones': '180x80x35 cm',
      'material': 'Pino',
      'peso': 24.0,
      'porcentaje_descuento': 0,
      'stock': 10,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'assets/images/prod_mesa_comedor.png',
      'codigo_barras': 'CHV-004',
    },
    {
      'id_producto': 5,
      'nombre': 'Mesa de Centro Minimalista',
      'descripcion': 'Mesa baja para sala de estar con repisa inferior.',
      'id_categoria': 1,
      'categorias': {'nombre': 'Sala de estar'},
      'precio': 140.00,
      'dimensiones': '100x60x45 cm',
      'material': 'Conacaste',
      'peso': 18.0,
      'porcentaje_descuento': 20,
      'stock': 7,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'assets/images/home4.png',
      'codigo_barras': 'CHV-005',
    },
    {
      'id_producto': 6,
      'nombre': 'Banca de Jardín Teca',
      'descripcion': 'Banca resistente a intemperie con barniz marino.',
      'id_categoria': 6,
      'categorias': {'nombre': 'Exterior'},
      'precio': 210.00,
      'dimensiones': '150x55x85 cm',
      'material': 'Teca',
      'peso': 28.0,
      'porcentaje_descuento': 0,
      'stock': 5,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'https://cdn.pixabay.com/photo/2020/10/18/09/16/bedroom-5664221_1280.jpg',
      'codigo_barras': 'CHV-006',
    },
    {
      'id_producto': 7,
      'nombre': 'Credenza Roble Minimalista',
      'descripcion': 'Aparador bajo con puertas lisas y acabado natural.',
      'id_categoria': 1,
      'categorias': {'nombre': 'Sala de estar'},
      'precio': 390.00,
      'dimensiones': '160x45x78 cm',
      'material': 'Roble',
      'peso': 42.0,
      'porcentaje_descuento': 10,
      'stock': 4,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'assets/images/home2.png',
      'codigo_barras': 'CHV-007',
    },
    {
      'id_producto': 8,
      'nombre': 'Juego de Comedor Familiar',
      'descripcion': 'Mesa amplia con seis sillas ergonómicas en roble.',
      'id_categoria': 2,
      'categorias': {'nombre': 'Comedor'},
      'precio': 680.00,
      'dimensiones': '200x95x75 cm',
      'material': 'Roble',
      'peso': 76.0,
      'porcentaje_descuento': 0,
      'stock': 3,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'assets/images/prod_mesa_comedor.png',
      'codigo_barras': 'CHV-008',
    },
    {
      'id_producto': 9,
      'nombre': 'Mesa Auxiliar de Sala',
      'descripcion': 'Mesa baja de líneas arquitectónicas en madera sólida.',
      'id_categoria': 1,
      'categorias': {'nombre': 'Sala de estar'},
      'precio': 185.00,
      'dimensiones': '100x60x38 cm',
      'material': 'Conacaste',
      'peso': 18.0,
      'porcentaje_descuento': 0,
      'stock': 7,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'assets/images/home1.png',
      'codigo_barras': 'CHV-009',
    },
    {
      'id_producto': 10,
      'nombre': 'Banco de Taller Artesanal',
      'descripcion': 'Banco robusto multiusos en madera curada de taller.',
      'id_categoria': 5,
      'categorias': {'nombre': 'Almacenamiento'},
      'precio': 145.00,
      'dimensiones': '120x40x45 cm',
      'material': 'Pino',
      'peso': 16.0,
      'porcentaje_descuento': 5,
      'stock': 6,
      'disponible': true,
      'tiene_envio': true,
      'url_imagen': 'assets/images/home3.png',
      'codigo_barras': 'CHV-010',
    },
  ];

  int _nextCartId = 1;
  final Map<String, List<Map<String, dynamic>>> cartByUser = {};
  final Map<String, Set<int>> favoritesByUser = {};
  int _nextPedidoId = 100;
  final Map<String, List<Map<String, dynamic>>> pedidosByUser = {};
}

class LocalAuthService extends SupabaseAuthService {
  final LocalDemoStore _store = LocalDemoStore.instance;

  @override
  Stream<AuthState> get onAuthStateChange => _store.authController.stream;

  @override
  User? getCurrentUser() => _store.currentUser;

  @override
  bool isSessionActive() => _store.currentUser != null;

  @override
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final expected = _store.passwords[normalized];
    if (expected == null || expected != password) {
      throw Exception('Credenciales inválidas. Usa cliente@chavarria.demo / Demo1234! o admin@chavarria.demo / Admin1234!');
    }

    final profile = _store.profiles.values.firstWhere(
      (p) => (p['correo'] as String).toLowerCase() == normalized,
    );

    final user = User(
      id: profile['id'] as String,
      appMetadata: const {},
      userMetadata: {'nombre': profile['nombre']},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: normalized,
    );

    _store.currentUser = user;
    _store.authController.add(const AuthState(AuthChangeEvent.signedIn, null));
    return AuthResponse(user: user);
  }

  @override
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    Map<String, dynamic>? metadata,
  }) async {
    final normalized = email.trim().toLowerCase();
    final id = 'demo-${DateTime.now().millisecondsSinceEpoch}';
    _store.passwords[normalized] = password;
    _store.profiles[id] = {
      'id': id,
      'nombre': metadata?['nombre'] ?? 'Cliente',
      'correo': normalized,
      'dui': metadata?['dui'],
      'direccion': metadata?['direccion'],
      'telefono': metadata?['telefono'],
      'role': 'customer',
      'created_at': DateTime.now().toIso8601String(),
    };

    final user = User(
      id: id,
      appMetadata: const {},
      userMetadata: metadata ?? const {},
      aud: 'authenticated',
      createdAt: DateTime.now().toIso8601String(),
      email: normalized,
    );

    _store.currentUser = user;
    _store.authController.add(const AuthState(AuthChangeEvent.signedIn, null));
    return AuthResponse(user: user);
  }

  @override
  Future<void> signOut() async {
    _store.currentUser = null;
    _store.authController.add(const AuthState(AuthChangeEvent.signedOut, null));
  }

  @override
  Future<void> resetPasswordForEmail(String email) async {
    // Simulado en modo local
  }

  @override
  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    return _store.profiles[userId];
  }

  @override
  Future<void> upsertProfile(Map<String, dynamic> profileData) async {
    final id = profileData['id'] as String;
    _store.profiles[id] = {...?_store.profiles[id], ...profileData};
  }

  @override
  Future<bool> isDuiRegistered(String dui) async {
    return _store.profiles.values.any((p) => p['dui'] == dui);
  }

  @override
  Future<bool> isEmailRegistered(String email) async {
    final normalized = email.trim().toLowerCase();
    return _store.profiles.values
        .any((p) => (p['correo'] as String).toLowerCase() == normalized);
  }
}

class LocalProductService extends ProductService {
  final LocalDemoStore _store = LocalDemoStore.instance;

  @override
  Future<List<Map<String, dynamic>>> getProducts() async {
    return List<Map<String, dynamic>>.from(_store.productos);
  }

  @override
  Future<Map<String, dynamic>?> getProductById(int id) async {
    return _store.productos
        .where((p) => p['id_producto'] == id)
        .firstOrNull;
  }

  @override
  Future<List<Map<String, dynamic>>> getCategories() async {
    return List<Map<String, dynamic>>.from(_store.categorias);
  }

  @override
  Future<Map<String, dynamic>> addProduct(
      Map<String, dynamic> productData) async {
    final cat = _store.categorias
        .where((c) => c['id_categoria'] == productData['id_categoria'])
        .firstOrNull;
    final created = {
      ...productData,
      'id_producto': _store._nextProductId++,
      'categorias': cat != null ? {'nombre': cat['nombre']} : null,
      'created_at': DateTime.now().toIso8601String(),
    };
    _store.productos.insert(0, created);
    return created;
  }

  @override
  Future<Map<String, dynamic>> updateProduct(
    int productId,
    Map<String, dynamic> productData,
  ) async {
    final idx =
        _store.productos.indexWhere((p) => p['id_producto'] == productId);
    final cat = _store.categorias
        .where((c) => c['id_categoria'] == productData['id_categoria'])
        .firstOrNull;
    final updated = {
      ..._store.productos[idx],
      ...productData,
      'id_producto': productId,
      'categorias': cat != null ? {'nombre': cat['nombre']} : null,
    };
    _store.productos[idx] = updated;
    return updated;
  }

  @override
  Future<void> deleteProduct(int productId) async {
    _store.productos.removeWhere((p) => p['id_producto'] == productId);
  }

  @override
  Future<String> uploadProductImage({
    required Uint8List bytes,
    required String fileName,
    String contentType = 'image/jpeg',
  }) async {
    return 'https://cdn.pixabay.com/photo/2016/11/18/17/20/living-room-1835923_1280.jpg';
  }
}

class LocalCartService extends CartService {
  final LocalDemoStore _store = LocalDemoStore.instance;

  @override
  Future<List<Map<String, dynamic>>> getCartItems(String userId) async {
    final rows = _store.cartByUser[userId] ?? const [];
    return rows.map((row) {
      final prod = _store.productos
          .where((p) => p['id_producto'] == row['producto_id'])
          .firstOrNull;
      return {
        'id': row['id'],
        'cantidad': row['cantidad'],
        'producto_id': row['producto_id'],
        'productos': prod,
      };
    }).toList();
  }

  @override
  Future<Map<String, dynamic>> addCartItem({
    required String userId,
    required int productoId,
    required int cantidad,
  }) async {
    final list = _store.cartByUser.putIfAbsent(userId, () => []);
    final id = _store._nextCartId++;
    list.add({
      'id': id,
      'user_id': userId,
      'producto_id': productoId,
      'cantidad': cantidad,
    });
    return {'id': id};
  }

  @override
  Future<void> updateCartItemQuantity({
    required String userId,
    required int productoId,
    required int cantidad,
  }) async {
    final list = _store.cartByUser[userId];
    if (list == null) return;
    for (final item in list) {
      if (item['producto_id'] == productoId) {
        item['cantidad'] = cantidad;
      }
    }
  }

  @override
  Future<void> removeCartItem(int itemId) async {
    for (final list in _store.cartByUser.values) {
      list.removeWhere((item) => item['id'] == itemId);
    }
  }

  @override
  Future<void> clearCart(String userId) async {
    _store.cartByUser[userId]?.clear();
  }
}

class LocalFavoritesService extends FavoritesService {
  final LocalDemoStore _store = LocalDemoStore.instance;

  @override
  Future<List<int>> getFavoriteProductIds(String userId) async {
    return (_store.favoritesByUser[userId] ?? const <int>{}).toList();
  }

  @override
  Future<void> addFavorite({
    required String userId,
    required int productoId,
  }) async {
    _store.favoritesByUser.putIfAbsent(userId, () => <int>{}).add(productoId);
  }

  @override
  Future<void> removeFavorite({
    required String userId,
    required int productoId,
  }) async {
    _store.favoritesByUser[userId]?.remove(productoId);
  }
}

class LocalPedidosService extends PedidosService {
  final LocalDemoStore _store = LocalDemoStore.instance;

  @override
  Future<Map<String, dynamic>> createPedido({
    required Map<String, dynamic> pedidoData,
    required List<Map<String, dynamic>> itemsData,
  }) async {
    final pedidoId = _store._nextPedidoId++;
    final userId = pedidoData['user_id'] as String;
    final created = {
      ...pedidoData,
      'id_pedido': pedidoId,
      'created_at': DateTime.now().toIso8601String(),
      'pedido_items': itemsData
          .map((item) => {
                ...item,
                'id': _store._nextPedidoId++,
                'pedido_id': pedidoId,
              })
          .toList(),
    };

    _store.pedidosByUser.putIfAbsent(userId, () => []).insert(0, created);
    return created;
  }

  @override
  Future<List<Map<String, dynamic>>> getUserPedidos(String userId) async {
    return List<Map<String, dynamic>>.from(
      _store.pedidosByUser[userId] ?? const [],
    );
  }
}
