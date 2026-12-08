import 'package:final_project/core/routing/cart_panel_controller.dart';
import 'package:final_project/core/theme/app_theme.dart';
import 'package:final_project/data/services/local_demo_services.dart';
import 'package:final_project/repositories/auth_repository.dart';
import 'package:final_project/repositories/cart_repository.dart';
import 'package:final_project/repositories/favoritos_repository.dart';
import 'package:final_project/repositories/pedidos_repository.dart';
import 'package:final_project/repositories/productos_usuario.dart';
import 'package:final_project/rutas.dart';
import 'package:final_project/viewmodels/auth/auth_viewmodel.dart';
import 'package:final_project/viewmodels/productos/carrito_viewmodel.dart';
import 'package:final_project/viewmodels/productos/productos_viewmodel.dart';
import 'package:final_project/viewmodels/servicios/favoritos.dart';
import 'package:final_project/viewmodels/servicios/viewmodel_pedidos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpRoute(
  WidgetTester tester,
  String route, {
  double width = 1440,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);

  final authRepo = AuthRepository(LocalAuthService());
  final authVM = AuthViewModel(authRepo);
  final productVM = ProductViewModel(ProductRepository(LocalProductService()));
  await productVM.loadProducts();
  final cartVM = CartViewModel(CartRepository(LocalCartService()), authRepo);
  final favVM =
      FavoritosViewModel(FavoritosRepository(LocalFavoritesService()), authRepo);
  final pedidosVM =
      PedidosViewModel(PedidosRepository(LocalPedidosService()), authRepo);
  final cartPanel = CartPanelController();
  final router = createAppRouter(authVM);
  router.go(route);

  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: Size(width, 900), disableAnimations: true),
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: authVM),
          ChangeNotifierProvider.value(value: productVM),
          ChangeNotifierProvider.value(value: cartVM),
          ChangeNotifierProvider.value(value: favVM),
          ChangeNotifierProvider.value(value: pedidosVM),
          ChangeNotifierProvider.value(value: cartPanel),
        ],
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          routerConfig: router,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Catalog renders editorial header, filters and products at desktop & mobile',
      (tester) async {
    await _pumpRoute(tester, '/catalogo', width: 1440);
    expect(find.text('10 piezas encontradas'), findsOneWidget);
    expect(find.text('Mesa de Comedor Roble'), findsOneWidget);

    await _pumpRoute(tester, '/catalogo?categoria=Comedor', width: 390);
    expect(find.text('2 piezas encontradas'), findsOneWidget);
    expect(find.text('Limpiar todo'), findsOneWidget);
  });

  testWidgets('Product detail renders gallery, specs and related pieces',
      (tester) async {
    await _pumpRoute(tester, '/producto/1', width: 1440);
    expect(find.text('Mesa de Comedor Roble'), findsWidgets);
    expect(find.text('Agregar a cotización'), findsOneWidget);
    expect(find.text('ESPECIFICACIONES'), findsOneWidget);
    expect(find.text('Piezas relacionadas'), findsOneWidget);
  });

  testWidgets('Favorites renders clean empty state without auth', (tester) async {
    await _pumpRoute(tester, '/favoritos', width: 1440);
    expect(find.text('Todavía no has guardado piezas.'), findsOneWidget);
  });

  testWidgets('Cart and Quote pages render cleanly without auth', (tester) async {
    await _pumpRoute(tester, '/carrito', width: 1440);
    expect(find.text('Tu lista de cotización está vacía.'), findsOneWidget);

    await _pumpRoute(tester, '/cotizar', width: 390);
    expect(find.text('Tu lista de cotización está vacía.'), findsOneWidget);
  });

  testWidgets('Contact and Terms pages render editorial layouts', (tester) async {
    await _pumpRoute(tester, '/contacto', width: 1440);
    expect(find.text('carpinteriachavarria@gmail.com'), findsWidgets);
    expect(find.text('Ruta Militar, Colonia San Francisco, San Miguel.'),
        findsWidgets);

    // Backward compatibility with /soporte
    await _pumpRoute(tester, '/soporte', width: 390);
    expect(find.text('Contacto'), findsWidgets);

    await _pumpRoute(tester, '/terminos', width: 1440);
    expect(find.text('Términos y condiciones'), findsWidgets);
    expect(find.text('1. Introducción'), findsOneWidget);
  });
}
