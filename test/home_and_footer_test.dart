import 'package:final_project/core/routing/cart_panel_controller.dart';
import 'package:final_project/core/theme/app_theme.dart';
import 'package:final_project/core/widgets/storefront_footer.dart';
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

Future<void> _pumpHomeAtWidth(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 960);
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

  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(
        size: Size(width, 960),
        disableAnimations: true,
      ),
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
  for (final width in const [390.0, 768.0, 1440.0, 1920.0]) {
    testWidgets(
      'Editorial landing renders all narrative sections and single footer at ${width.toInt()}px',
      (tester) async {
        await _pumpHomeAtWidth(tester, width);

        expect(find.text('Muebles para vivir mejor.'), findsOneWidget);
        expect(find.text('Colecciones de mobiliario'), findsOneWidget);
        expect(find.text('Piezas destacadas'), findsOneWidget);
        expect(find.text('Roble, cedro, pino y teca.'), findsOneWidget);
        expect(
          find.text('Espacios construidos alrededor de la madera natural.'),
          findsOneWidget,
        );
        expect(find.text('Hecho a mano'), findsOneWidget);
        expect(find.text('¿Tienes un proyecto o medida especial?'),
            findsOneWidget);
        expect(find.byType(StorefrontFooter), findsOneWidget);
      },
    );
  }

  testWidgets('Featured products filter toggles between Todas and Con descuento',
      (tester) async {
    await _pumpHomeAtWidth(tester, 1440);

    expect(find.text('Mesa de Comedor Roble'), findsOneWidget);
    expect(find.text('Cama Matrimonial Pino'), findsOneWidget);

    await Scrollable.ensureVisible(
      tester.element(find.text('Con descuento')),
      alignment: 0.4,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Con descuento'));
    await tester.pumpAndSettle();

    expect(find.text('Mesa de Comedor Roble'), findsOneWidget);
    expect(find.text('Cama Matrimonial Pino'), findsNothing);
  });
}
