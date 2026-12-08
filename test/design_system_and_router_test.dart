import 'dart:ui' show PointerDeviceKind;
import 'package:final_project/core/routing/cart_panel_controller.dart';
import 'package:final_project/core/theme/app_colors.dart';
import 'package:final_project/core/theme/app_theme.dart';
import 'package:final_project/core/theme/app_tokens.dart';
import 'package:final_project/core/widgets/storefront_icon_button.dart';
import 'package:final_project/data/models/productos.dart';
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
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Widget _buildTestApp({
  required double width,
  String initialRoute = '/',
  bool disableAnimations = false,
  ProductViewModel? productVMOverride,
}) {
  final authRepo = AuthRepository(LocalAuthService());
  final authVM = AuthViewModel(authRepo);
  final productVM = productVMOverride ??
      ProductViewModel(ProductRepository(LocalProductService()));
  final cartVM = CartViewModel(CartRepository(LocalCartService()), authRepo);
  final favVM =
      FavoritosViewModel(FavoritosRepository(LocalFavoritesService()), authRepo);
  final pedidosVM =
      PedidosViewModel(PedidosRepository(LocalPedidosService()), authRepo);
  final cartPanel = CartPanelController();
  final router = createAppRouter(authVM);
  if (initialRoute != '/') {
    router.go(initialRoute);
  }

  return MediaQuery(
    data: MediaQueryData(
      size: Size(width, 900),
      disableAnimations: disableAnimations,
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
  );
}

void main() {
  test('Design System tokens, motion tokens and ThemeData match brand palette',
      () {
    final theme = AppTheme.lightTheme;
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.secondary, AppColors.accent);
    expect(theme.colorScheme.primaryContainer, AppColors.surfaceSecondary);
    expect(theme.colorScheme.onSurface, AppColors.textPrimary);

    expect(StorefrontMotionTokens.micro, const Duration(milliseconds: 150));
    expect(StorefrontMotionTokens.component, const Duration(milliseconds: 220));
    expect(StorefrontMotionTokens.panel, const Duration(milliseconds: 280));
    expect(StorefrontMotionTokens.maxHoverScale, 1.06);

    expect(AppBreakpoints.isMobile(390), isTrue);
    expect(AppBreakpoints.isTablet(768), isTrue);
    expect(AppBreakpoints.isDesktop(1024), isTrue);
    expect(AppBreakpoints.isWide(1440), isTrue);
  });

  testWidgets('StorefrontShell renders single editorial header on desktop',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _buildTestApp(width: 1440, initialRoute: '/ruta-inexistente'),
    );
    await tester.pumpAndSettle();

    expect(find.text('CHAVARRÍA'), findsOneWidget);
    expect(find.text('Inicio'), findsOneWidget);
    expect(find.text('Catálogo'), findsOneWidget);
    expect(find.text('Contacto'), findsOneWidget);
    expect(find.byType(IconButton), findsNothing);
    expect(find.byType(PopupMenuButton), findsNothing);
    expect(find.byType(Tooltip), findsNothing);
    expect(find.text('404'), findsOneWidget);
  });

  testWidgets('StorefrontShell adapts header on mobile with custom menu',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _buildTestApp(width: 390, initialRoute: '/soporte'),
    );
    await tester.pumpAndSettle();

    expect(find.text('CHAVARRÍA'), findsWidgets);
    expect(find.byIcon(Icons.menu), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsNothing);
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Catálogo'), findsWidgets);
    expect(find.text('Iniciar sesión'), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  });

  testWidgets(
      'Admin route redirects unauthenticated user to /admin/login without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final authRepo = AuthRepository(LocalAuthService());
    final authVM = AuthViewModel(authRepo);
    final productVM =
        ProductViewModel(ProductRepository(LocalProductService()));
    final cartVM =
        CartViewModel(CartRepository(LocalCartService()), authRepo);
    final favVM = FavoritosViewModel(
        FavoritosRepository(LocalFavoritesService()), authRepo);
    final pedidosVM =
        PedidosViewModel(PedidosRepository(LocalPedidosService()), authRepo);
    final cartPanel = CartPanelController();
    final router = createAppRouter(authVM);
    router.go('/admin');

    await tester.pumpWidget(
      MultiProvider(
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
    );
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.toString(),
      '/admin/login',
    );
  });

  testWidgets(
      'Search expands with autofocus, debounces, shows no-results and closes',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _buildTestApp(width: 1280, initialRoute: '/ruta-inexistente'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();

    expect(
      find.text('Escribe el nombre de un mueble o categoría para buscar.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'Inexistente');
    await tester.pump(const Duration(milliseconds: 160));
    await tester.pumpAndSettle();

    expect(find.text('Sin resultados para «Inexistente».'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(find.text('Sin resultados para «Inexistente».'), findsNothing);
  });

  testWidgets(
      'Hover, exit, press, focus and rapid toggles cause no layout shift',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _buildTestApp(width: 1280, initialRoute: '/ruta-inexistente'),
    );
    await tester.pumpAndSettle();

    final navFinder = find.text('Catálogo').first;
    final initialRect = tester.getRect(navFinder);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(location: Offset.zero);
    addTearDown(gesture.removePointer);

    await gesture.moveTo(tester.getCenter(navFinder));
    await tester.pump(const Duration(milliseconds: 160));
    expect(tester.getRect(navFinder), initialRect);

    await gesture.moveTo(Offset.zero);
    await tester.pump(const Duration(milliseconds: 160));
    expect(tester.getRect(navFinder), initialRect);

    // Rapid consecutive cart open/close toggles
    final bagFinder = find.byIcon(Icons.shopping_bag_outlined);
    await tester.tap(bagFinder);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(bagFinder);
    await tester.pumpAndSettle();

    expect(find.text('Tu cotización'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Tu cotización'), findsNothing);
  });

  testWidgets('Reduced motion sets effective motion duration to zero',
      (tester) async {
    Duration? capturedDuration;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Builder(
          builder: (context) {
            capturedDuration = StorefrontMotionTokens.effective(
              context,
              StorefrontMotionTokens.panel,
            );
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(capturedDuration, Duration.zero);

    // Also verify StorefrontIconButton renders cleanly under reduced motion
    await tester.pumpWidget(
      _buildTestApp(
        width: 1280,
        initialRoute: '/ruta-inexistente',
        disableAnimations: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(StorefrontIconButton), findsWidgets);
  });

  test('Producto model sanity check for search suggestions', () {
    final p = Producto.fromMap({
      'id_producto': 1,
      'nombre': 'Mesa Nogal',
      'precio': 320,
      'porcentaje_descuento': 0,
      'stock': 2,
      'disponible': true,
    });
    expect(p.precioFinal, 320);
  });
}
