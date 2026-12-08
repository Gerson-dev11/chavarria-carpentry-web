import 'package:final_project/data/services/auth_service.dart';
import 'package:final_project/data/services/cart_service.dart';
import 'package:final_project/data/services/favorites_service.dart';
import 'package:final_project/data/services/local_demo_services.dart';
import 'package:final_project/data/services/pedidos.dart';
import 'package:final_project/data/services/products_service.dart';
import 'package:final_project/repositories/auth_repository.dart';
import 'package:final_project/repositories/cart_repository.dart';
import 'package:final_project/repositories/favoritos_repository.dart';
import 'package:final_project/repositories/pedidos_repository.dart';
import 'package:final_project/repositories/productos_usuario.dart';
import 'package:final_project/rutas.dart';
import 'package:final_project/supabase.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:final_project/viewmodels/servicios/viewmodel_pedidos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  await initializeSupabase();
  runApp(const MyAppProviders());
}

class MyAppProviders extends StatefulWidget {
  const MyAppProviders({super.key});

  @override
  State<MyAppProviders> createState() => _MyAppProvidersState();
}

class _MyAppProvidersState extends State<MyAppProviders> {
  late final AuthRepository _authRepository;
  late final ProductRepository _productRepository;
  late final CartRepository _cartRepository;
  late final FavoritosRepository _favoritosRepository;
  late final PedidosRepository _pedidosRepository;

  late final AuthViewModel _authViewModel;
  late final ProductViewModel _productViewModel;
  late final CartViewModel _cartViewModel;
  late final FavoritosViewModel _favoritosViewModel;
  late final PedidosViewModel _pedidosViewModel;
  late final GoRouter _router;

  String? _lastUserId;

  @override
  void initState() {
    super.initState();

    final useSupabase = SupabaseConfig.isConfigured;
    _authRepository = AuthRepository(
      useSupabase ? SupabaseAuthService() : LocalAuthService(),
    );
    _productRepository = ProductRepository(
      useSupabase ? ProductService() : LocalProductService(),
    );
    _cartRepository = CartRepository(
      useSupabase ? CartService() : LocalCartService(),
    );
    _favoritosRepository = FavoritosRepository(
      useSupabase ? FavoritesService() : LocalFavoritesService(),
    );
    _pedidosRepository = PedidosRepository(
      useSupabase ? PedidosService() : LocalPedidosService(),
    );

    _authViewModel = AuthViewModel(_authRepository);
    _productViewModel = ProductViewModel(_productRepository);
    _cartViewModel = CartViewModel(_cartRepository, _authRepository);
    _favoritosViewModel =
        FavoritosViewModel(_favoritosRepository, _authRepository);
    _pedidosViewModel = PedidosViewModel(_pedidosRepository, _authRepository);

    _router = createAppRouter(_authViewModel);

    _authViewModel.addListener(_onAuthChanged);

    Future.microtask(() async {
      await _authViewModel.initialize();
      await _productViewModel.loadProducts();
      _syncUserScopedStores(force: true);
    });
  }

  void _onAuthChanged() {
    final currentId = _authViewModel.currentUserId;
    if (currentId != _lastUserId) {
      _syncUserScopedStores(force: true);
    }
  }

  void _syncUserScopedStores({bool force = false}) {
    final currentId = _authViewModel.currentUserId;
    _lastUserId = currentId;
    if (currentId == null) {
      _cartViewModel.limpiarCarritoLocal();
      _favoritosViewModel.clear();
      _pedidosViewModel.clear();
    } else {
      _cartViewModel.loadItemsFromSupabase(force: force);
      _favoritosViewModel.loadFavorites(force: force);
    }
  }

  @override
  void dispose() {
    _authViewModel.removeListener(_onAuthChanged);
    _authViewModel.dispose();
    _productViewModel.dispose();
    _cartViewModel.dispose();
    _favoritosViewModel.dispose();
    _pedidosViewModel.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authViewModel),
        ChangeNotifierProvider.value(value: _productViewModel),
        ChangeNotifierProvider.value(value: _cartViewModel),
        ChangeNotifierProvider.value(value: _favoritosViewModel),
        ChangeNotifierProvider.value(value: _pedidosViewModel),
      ],
      child: MyApp(router: _router),
    );
  }
}

class MyApp extends StatelessWidget {
  final GoRouter router;

  const MyApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Carpintería Chavarría',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
